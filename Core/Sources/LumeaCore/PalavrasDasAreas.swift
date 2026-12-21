// Dicionário de palavras por área e subtema, para o texto escrito nas imagens (rodada 7a, item 54.1).
// Primeira versão do Programador. O Redator revisa (pedido no relato da 7a).
// Regras: minúsculo e sem acento; "*" no fim vale como começo de palavra; expressão com espaço vale inteira.
// Evite palavras curtas que aparecem em qualquer frase ("time", "free", "show", "light").
// O teste PalavrasDasAreasTests confere o formato, as 10 áreas e os subtemas.

enum PalavrasDasAreas {
    static let json = #"""
{
  "versao": 1,
  "areas": [
    {
      "area": "health_body",
      "pt": ["saude", "saudavel", "corpo", "bem estar", "vitalidade"],
      "en": ["health*", "body", "wellness", "wellbeing", "well being", "vitality"],
      "subtemas": [
        {"id": "health_body.food", "pt": ["alimentacao", "comida saudavel", "comer bem", "salada", "fruta*", "verdura*", "legume*", "nutri*", "dieta", "vegan*", "refeic*", "agua"], "en": ["nutrition", "healthy food", "eat clean", "clean eating", "salad", "fruit*", "veggie*", "vegetable*", "meal prep", "diet", "vegan", "plant based", "hydrat*", "water"]},
        {"id": "health_body.movement", "pt": ["treino*", "treinar", "academia", "malhar", "corrida", "correr", "exercicio*", "musculacao", "pilates", "suor", "forca", "maratona"], "en": ["workout*", "training", "gym", "fitness", "fit", "running", "exercise*", "strong", "strength", "sweat", "cardio", "squat*", "marathon"]},
        {"id": "health_body.rest", "pt": ["descanso", "descansar", "sono", "dormir", "pausa", "relaxar"], "en": ["sleep", "rest", "nap", "relax*", "slow down"]},
        {"id": "health_body.energy", "pt": ["energia", "autocuidado", "skincare", "pele", "cuidar de mim", "spa"], "en": ["energy", "self care", "selfcare", "skincare", "skin", "glow*", "healing", "spa"]}
      ]
    },
    {
      "area": "finances",
      "pt": ["dinheiro", "financ*", "rica", "rico", "riqueza", "prosper*"],
      "en": ["money", "financ*", "rich", "wealth*", "prosper*"],
      "subtemas": [
        {"id": "finances.savings", "pt": ["economi*", "poupar", "poupanca", "reserva", "guardar dinheiro", "orcamento", "divida*", "sem dividas"], "en": ["saving*", "save money", "budget*", "debt*", "debt free", "emergency fund", "cash"]},
        {"id": "finances.investing", "pt": ["invest*", "acoes", "bolsa de valores", "renda passiva", "juros", "patrimonio", "dividendo*"], "en": ["invest*", "stock*", "passive income", "compound*", "portfolio", "dividend*", "assets"]},
        {"id": "finances.freedom", "pt": ["liberdade financeira", "independencia financeira", "abundancia", "milion*", "luxo"], "en": ["financial freedom", "abundan*", "millionaire", "luxury", "six figures", "seven figures"]},
        {"id": "finances.business", "pt": ["negocio*", "empreend*", "empresa", "cliente*", "vendas", "lucro", "minha marca"], "en": ["business*", "entrepreneur*", "ceo", "startup", "sales", "profit", "boss"]}
      ]
    },
    {
      "area": "career",
      "pt": ["carreira", "trabalho", "profissional", "emprego"],
      "en": ["career", "job", "professional"],
      "subtemas": [
        {"id": "career.workspace", "pt": ["escritorio", "produtiv*", "home office", "foco no trabalho"], "en": ["work", "office", "productiv*", "hustle", "desk", "workspace", "work hard"]},
        {"id": "career.stage", "pt": ["palco", "palestra*", "reconhecimento", "sucesso", "conquista*", "premio", "promocao"], "en": ["stage", "speaker", "speech", "recognition", "success*", "achieve*", "award", "promotion", "spotlight"]},
        {"id": "career.study", "pt": ["estud*", "faculdade", "universidade", "diploma", "formatura", "mestrado", "doutorado", "concurso", "prova", "provas", "aprovad*"], "en": ["study*", "college", "university", "degree", "exam*", "graduat*", "student*", "school"]},
        {"id": "career.team", "pt": ["equipe", "lideranca", "lider", "reuniao", "gestao", "colegas"], "en": ["team*", "leader*", "meeting", "management", "manager", "colleague*"]}
      ]
    },
    {
      "area": "love",
      "pt": ["amor", "amar"],
      "en": ["love", "loved"],
      "subtemas": [
        {"id": "love.couple", "pt": ["namor*", "casal", "parceiro", "parceira", "relacionamento", "beijo", "abraco", "marido", "esposa"], "en": ["couple", "partner", "relationship", "soulmate", "kiss", "hug", "boyfriend", "girlfriend", "husband", "wife"]},
        {"id": "love.romance", "pt": ["encontro", "romance", "romantic*", "paixao", "jantar romantico"], "en": ["date night", "romance", "romantic", "valentine"]},
        {"id": "love.wedding", "pt": ["casamento", "casar", "noiva", "noivo", "noivado", "alianca"], "en": ["wedding", "marry", "married", "bride", "groom", "engaged", "engagement"]},
        {"id": "love.selflove", "pt": ["amor proprio", "me amo", "autoestima", "eu me amo", "me valorizo"], "en": ["self love", "selflove", "love yourself", "self worth", "self esteem", "worthy"]}
      ]
    },
    {
      "area": "family",
      "pt": ["familia", "familiar*"],
      "en": ["family", "families"],
      "subtemas": [
        {"id": "family.children", "pt": ["filho*", "filha*", "bebe", "crianca*", "maternidade", "gravidez", "mae de"], "en": ["kid", "kids", "child", "children", "baby", "babies", "motherhood", "pregnan*", "son", "daughter"]},
        {"id": "family.gathering", "pt": ["reuniao de familia", "almoco de domingo", "natal", "juntos"], "en": ["together", "reunion", "sunday lunch", "christmas", "holidays"]},
        {"id": "family.play", "pt": ["brincar", "brincadeira*", "diversao", "parquinho"], "en": ["play", "playing", "playtime", "playground"]},
        {"id": "family.care", "pt": ["cuidar", "meus pais", "avo", "avos"], "en": ["caring", "parents", "grandma", "grandpa", "grandparents"]}
      ]
    },
    {
      "area": "spirituality",
      "pt": ["espiritual*", "alma", "universo", "intuicao", "manifest*", "vibracao"],
      "en": ["spiritual*", "soul", "universe", "intuition", "manifest*", "high vibe*", "vibration"],
      "subtemas": [
        {"id": "spirituality.meditation", "pt": ["medit*", "respir*", "paz interior", "presenca", "mente calma", "silencio", "mindfulness", "paz"], "en": ["meditat*", "breath*", "inner peace", "mindful*", "presence", "calm", "stillness", "peace"]},
        {"id": "spirituality.nature", "pt": ["natureza", "floresta", "lua", "terra"], "en": ["nature", "forest", "moon", "mother earth"]},
        {"id": "spirituality.gratitude", "pt": ["gratidao", "grata", "grato", "agradec*", "abencoad*"], "en": ["grateful", "gratitude", "thankful", "blessed", "blessing*"]},
        {"id": "spirituality.yoga", "pt": ["yoga", "ioga", "namaste", "chakra*"], "en": ["yoga", "namaste", "chakra*"]},
        {"id": "spirituality.faith", "pt": ["fe", "deus", "oracao", "orar", "igreja", "jesus", "biblia", "salmo*", "divino"], "en": ["faith", "god", "pray", "prayer*", "church", "jesus", "bible", "psalm*", "divine"]}
      ]
    },
    {
      "area": "home",
      "pt": ["lar", "minha casa"],
      "en": ["home", "my home"],
      "subtemas": [
        {"id": "home.own_home", "pt": ["casa propria", "casa dos sonhos", "apartamento", "mudanca", "imovel"], "en": ["dream home", "dream house", "house", "apartment", "new home", "real estate"]},
        {"id": "home.decor", "pt": ["decoracao", "decor", "sala de estar", "quarto", "cozinha", "aconchego", "aconchegante"], "en": ["decor", "interior*", "living room", "bedroom", "kitchen", "cozy", "furniture"]},
        {"id": "home.garden", "pt": ["jardim", "plantas", "horta"], "en": ["garden*", "plants", "houseplant*"]},
        {"id": "home.order", "pt": ["organiza*", "limpeza", "arrumar", "minimalis*", "faxina", "desapego"], "en": ["organiz*", "declutter*", "tidy", "cleaning", "minimalis*"]}
      ]
    },
    {
      "area": "travel",
      "pt": ["viag*", "viajar", "ferias", "conhecer o mundo", "mundo"],
      "en": ["travel*", "trip", "trips", "vacation", "world", "wanderlust", "abroad"],
      "subtemas": [
        {"id": "travel.beach", "pt": ["praia", "mar", "ilha", "verao", "oceano"], "en": ["beach", "sea", "ocean", "island", "summer", "tropical"]},
        {"id": "travel.mountains", "pt": ["montanha*", "trilha", "neve", "serra"], "en": ["mountain*", "hiking", "hike", "snow", "alps"]},
        {"id": "travel.cities", "pt": ["cidade*", "paris", "nova york", "toquio", "londres", "roma", "europa", "japao"], "en": ["city", "cities", "paris", "new york", "tokyo", "london", "rome", "europe", "japan"]},
        {"id": "travel.adventure", "pt": ["aventura*", "mochil*", "passaporte", "aviao", "explorar", "roteiro"], "en": ["adventure*", "passport", "explore*", "journey", "flight", "backpack*"]}
      ]
    },
    {
      "area": "personal_growth",
      "pt": ["crescimento", "evoluir", "evolucao", "melhor versao", "autoconhecimento"],
      "en": ["growth", "grow", "best version", "self improvement", "level up"],
      "subtemas": [
        {"id": "personal_growth.reading", "pt": ["ler", "leitura", "livro*", "ler mais"], "en": ["read", "reading", "book", "books", "library"]},
        {"id": "personal_growth.discipline", "pt": ["disciplina", "rotina", "habito*", "constancia", "foco", "metas", "objetivo*", "planejamento", "acordar cedo", "consistencia"], "en": ["discipline", "routine*", "habit*", "consistency", "consistent", "focus", "goal", "goals", "planning", "planner", "wake up early", "morning routine", "5am"]},
        {"id": "personal_growth.skills", "pt": ["aprender", "habilidade*", "idioma*", "ingles", "aprendizado"], "en": ["skill*", "language*", "learn", "learning", "learn something new"]},
        {"id": "personal_growth.confidence", "pt": ["confianca", "autoconfianca", "coragem", "acredit*", "capaz", "mentalidade", "eu consigo", "eu posso"], "en": ["confiden*", "courage", "brave", "believe", "mindset", "fearless", "you can", "i can", "capable"]}
      ]
    },
    {
      "area": "leisure",
      "pt": ["lazer", "hobby", "hobbies", "divertir"],
      "en": ["leisure", "hobby", "hobbies", "have fun"],
      "subtemas": [
        {"id": "leisure.creativity", "pt": ["arte", "criativ*", "pintar", "pintura", "desenh*", "fotografia", "escrever", "artesanato", "danca", "dancar"], "en": ["art", "artist", "creativ*", "painting", "paint", "drawing", "draw", "photography", "writing", "craft*", "dance", "dancing"]},
        {"id": "leisure.music", "pt": ["musica", "cantar", "violao", "piano"], "en": ["music", "sing", "singing", "song", "songs", "guitar", "piano", "concert"]},
        {"id": "leisure.friends", "pt": ["amig*", "amizade", "festa", "risada", "brinde"], "en": ["friend*", "friendship", "party", "laugh*", "cheers", "girls night"]},
        {"id": "leisure.outdoors", "pt": ["ar livre", "piquenique", "acampar", "passeio", "por do sol"], "en": ["outdoors", "picnic", "camping", "sunset"]}
      ]
    }
  ]
}
"""#
}
