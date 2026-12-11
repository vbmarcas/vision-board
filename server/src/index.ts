/** Ponto de entrada do Worker da Cloudflare. */
import { lerConfig, type Env } from "./config";
import { IAClaude } from "./ia";
import { ArmazemDurable, ContadorGlobalDurable, NOME_DO_GLOBAL } from "./limites";
import { criarServidor } from "./servidor";

export { Instalacao } from "./limites";

export default {
  async fetch(requisicao: Request, env: Env): Promise<Response> {
    const config = lerConfig(env);
    const servidor = criarServidor({
      config,
      ia: new IAClaude({ apiKey: env.ANTHROPIC_API_KEY ?? "", modelo: config.modelo, esforco: config.esforco }),
      armazem: (instalacao) => new ArmazemDurable(env.INSTALACOES.get(env.INSTALACOES.idFromName(instalacao))),
      global: () => new ContadorGlobalDurable(env.INSTALACOES.get(env.INSTALACOES.idFromName(NOME_DO_GLOBAL))),
    });
    return servidor(requisicao);
  },
} satisfies ExportedHandler<Env>;
