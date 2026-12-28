// Dicionário de palavras por área e subtema, para o texto escrito nas imagens (rodada 7a, item 54.1).
// Primeira versão do Programador, revisada pelo Redator em 21/12/2026: tiradas as palavras ambíguas e acrescentadas as comuns em frases de Pinterest.
// Em 22/12/2026 (rodada 8b, Gerente) entraram 13 subtemas (academia, carro, bebê...), com palavras que já estavam em outros da mesma área.
// Em 21/12/2026 (R22.1) entrou a área "studies" (Estudos) e saíram de Carreira e Desenvolvimento pessoal as palavras que passaram para ela.
// Regras: minúsculo e sem acento; "*" no fim vale como começo de palavra; expressão com espaço vale inteira.
// Evite palavras curtas que aparecem em qualquer frase ("time", "free", "show", "light").
// Em 28/12/2026 (rodada 10, decisão 56) entrou "self_care" (Autocuidado e beleza), e amigos passou para Família.
// O teste PalavrasDasAreasTests confere o formato, as áreas e os subtemas.

enum PalavrasDasAreas {
    static let json = #"""
{
  "versao": 1,
  "areas": [
    {
      "area": "health_body",
      "pt": [
        "saude",
        "saudavel",
        "corpo",
        "bem estar",
        "vitalidade"
      ],
      "en": [
        "health*",
        "body",
        "wellness",
        "wellbeing",
        "well being",
        "vitality"
      ],
      "subtemas": [
        {
          "id": "health_body.food",
          "pt": [
            "alimentacao",
            "comida saudavel",
            "comer bem",
            "salada",
            "fruta*",
            "verdura*",
            "legume*",
            "nutri*",
            "dieta",
            "vegan*",
            "refeic*",
            "hidrata*",
            "smoothie",
            "suco verde",
            "detox",
            "proteina",
            "habitos saudaveis"
          ],
          "en": [
            "nutrition",
            "healthy food",
            "eat clean",
            "clean eating",
            "salad",
            "fruit*",
            "veggie*",
            "vegetable*",
            "meal prep",
            "diet",
            "vegan",
            "plant based",
            "hydrat*",
            "smoothie",
            "detox",
            "protein",
            "healthy habits",
            "healthy lifestyle"
          ]
        },
        {
          "id": "health_body.movement",
          "pt": [
            "corrida",
            "correr",
            "exercicio*",
            "pilates",
            "suor",
            "maratona",
            "caminhada",
            "yoga flow",
            "emagrec*"
          ],
          "en": [
            "running",
            "exercise*",
            "sweat",
            "cardio",
            "marathon",
            "walking",
            "pilates",
            "weight loss"
          ]
        },
        {
          "id": "health_body.rest",
          "pt": [
            "descanso",
            "descansar",
            "sono",
            "dormir",
            "relaxar"
          ],
          "en": [
            "sleep",
            "rest",
            "nap",
            "relax*",
            "slow down"
          ]
        },
        {
          "id": "health_body.energy",
          "pt": [
            "saude mental",
            "terapia"
          ],
          "en": [
            "mental health",
            "therapy"
          ]
        },
        {
          "id": "health_body.gym",
          "pt": [
            "treino*",
            "treinar",
            "academia",
            "malhar",
            "musculacao",
            "halter*",
            "ganhar massa"
          ],
          "en": [
            "workout*",
            "training",
            "gym",
            "fitness",
            "strength",
            "squat*",
            "gym girl",
            "lift*",
            "dumbbell*",
            "deadlift*"
          ]
        }
      ]
    },
    {
      "area": "finances",
      "pt": [
        "dinheiro",
        "financ*",
        "rica",
        "rico",
        "riqueza",
        "prosper*",
        "meta financeira",
        "vida financeira"
      ],
      "en": [
        "money",
        "financ*",
        "rich",
        "wealth*",
        "prosper*",
        "financial goals",
        "money goals"
      ],
      "subtemas": [
        {
          "id": "finances.savings",
          "pt": [
            "economi*",
            "poupar",
            "poupanca",
            "guardar dinheiro",
            "orcamento",
            "divida*",
            "sem dividas",
            "pagar dividas",
            "quitar",
            "meta financeira"
          ],
          "en": [
            "saving*",
            "save money",
            "budget*",
            "debt*",
            "debt free",
            "emergency fund",
            "cash",
            "pay off",
            "financial goals",
            "money goals"
          ]
        },
        {
          "id": "finances.investing",
          "pt": [
            "invest*",
            "bolsa de valores",
            "renda passiva",
            "juros",
            "patrimonio",
            "dividendo*",
            "renda extra",
            "primeiro milhao"
          ],
          "en": [
            "invest*",
            "stock*",
            "passive income",
            "compound*",
            "portfolio",
            "dividend*",
            "assets",
            "extra income",
            "side hustle",
            "first million",
            "money mindset",
            "make money"
          ]
        },
        {
          "id": "finances.freedom",
          "pt": [
            "liberdade financeira",
            "independencia financeira",
            "abundancia",
            "milion*",
            "ganhar dinheiro",
            "mentalidade de abundancia"
          ],
          "en": [
            "financial freedom",
            "abundan*",
            "millionaire",
            "six figures",
            "seven figures",
            "abundance mindset"
          ]
        },
        {
          "id": "finances.business",
          "pt": [
            "negocio*",
            "empreend*",
            "empresa",
            "cliente*",
            "vendas",
            "lucro",
            "minha marca"
          ],
          "en": [
            "business*",
            "entrepreneur*",
            "ceo",
            "startup",
            "sales",
            "profit"
          ]
        },
        {
          "id": "finances.car",
          "pt": [
            "meu carro",
            "carro novo",
            "carro dos sonhos",
            "primeiro carro",
            "minha moto",
            "cnh"
          ],
          "en": [
            "dream car",
            "new car",
            "first car",
            "my car",
            "motorcycle*"
          ]
        },
        {
          "id": "finances.purchases",
          "pt": [
            "luxo",
            "vida de luxo",
            "sonho de consumo",
            "compras",
            "fazer compras",
            "dia de compras",
            "comprar",
            "bolsa de grife",
            "bolsa nova",
            "relogio novo",
            "celular novo",
            "presente para mim",
            "me dei de presente"
          ],
          "en": [
            "luxury",
            "luxury life",
            "luxury lifestyle",
            "shopping",
            "shopping spree",
            "wishlist",
            "wish list",
            "designer bag",
            "new phone",
            "new watch",
            "big purchase"
          ]
        }
      ]
    },
    {
      "area": "career",
      "pt": [
        "carreira",
        "trabalho",
        "profissional",
        "emprego",
        "carreira dos sonhos"
      ],
      "en": [
        "career",
        "job",
        "professional",
        "dream career",
        "career goals"
      ],
      "subtemas": [
        {
          "id": "career.workspace",
          "pt": [
            "produtiv*",
            "home office",
            "foco no trabalho",
            "freelanc*"
          ],
          "en": [
            "productiv*",
            "hustle",
            "desk",
            "workspace",
            "work hard",
            "freelanc*",
            "work from home"
          ]
        },
        {
          "id": "career.stage",
          "pt": [
            "palco",
            "palestra*",
            "reconhecimento",
            "premio",
            "promocao"
          ],
          "en": [
            "speaker",
            "speech",
            "recognition",
            "award",
            "promotion",
            "spotlight",
            "promoted",
            "career goals"
          ]
        },
        {
          "id": "career.study",
          "pt": [
            "certificacao",
            "especializacao",
            "capacitacao",
            "curso profissionalizante",
            "pos graduacao"
          ],
          "en": [
            "certification",
            "upskill*",
            "professional course",
            "workshop",
            "postgraduate"
          ]
        },
        {
          "id": "career.team",
          "pt": [
            "equipe",
            "lideranca",
            "lider",
            "reuniao",
            "gestao",
            "colegas"
          ],
          "en": [
            "team*",
            "leader*",
            "meeting",
            "management",
            "manager",
            "colleague*"
          ]
        },
        {
          "id": "career.office",
          "pt": [
            "escritorio",
            "carreira dos sonhos",
            "emprego dos sonhos",
            "novo emprego",
            "curriculo",
            "entrevista de emprego"
          ],
          "en": [
            "office",
            "dream job",
            "new job",
            "resume",
            "interview",
            "networking",
            "boss babe"
          ]
        },
        {
          "id": "career.tech",
          "pt": [
            "programacao",
            "programar",
            "programador*",
            "tecnologia",
            "software"
          ],
          "en": [
            "coding",
            "programmer*",
            "developer*",
            "software",
            "tech"
          ]
        }
      ]
    },
    {
      "area": "love",
      "pt": [
        "amar",
        "amor da minha vida",
        "amor verdadeiro"
      ],
      "en": [
        "love of my life",
        "true love"
      ],
      "subtemas": [
        {
          "id": "love.couple",
          "pt": [
            "namor*",
            "casal",
            "parceiro",
            "parceira",
            "relacionamento",
            "beijo",
            "abraco",
            "marido",
            "esposa",
            "amor da minha vida",
            "amor verdadeiro",
            "dia dos namorados"
          ],
          "en": [
            "couple",
            "partner",
            "relationship",
            "soulmate",
            "kiss",
            "hug",
            "boyfriend",
            "girlfriend",
            "husband",
            "wife",
            "love of my life",
            "true love",
            "couple goals",
            "couples"
          ]
        },
        {
          "id": "love.romance",
          "pt": [
            "encontro",
            "romance",
            "romantic*",
            "paixao",
            "jantar romantico"
          ],
          "en": [
            "date night",
            "romance",
            "romantic",
            "valentine"
          ]
        },
        {
          "id": "love.wedding",
          "pt": [
            "casamento",
            "casar",
            "noiva",
            "noivo",
            "noivado",
            "alianca",
            "pedido de casamento",
            "anel de noivado"
          ],
          "en": [
            "wedding",
            "marry",
            "married",
            "bride",
            "groom",
            "proposal",
            "engagement ring",
            "wedding day"
          ]
        }
      ]
    },
    {
      "area": "travel",
      "pt": [
        "viag*",
        "viajar",
        "ferias",
        "conhecer o mundo",
        "viagem dos sonhos",
        "dar a volta ao mundo",
        "pelo mundo"
      ],
      "en": [
        "travel*",
        "trip",
        "trips",
        "vacation",
        "wanderlust",
        "abroad",
        "around the world",
        "travel goals",
        "bucket list trip"
      ],
      "subtemas": [
        {
          "id": "travel.beach",
          "pt": [
            "praia",
            "mar",
            "ilha",
            "verao",
            "oceano",
            "caribe",
            "maldivas",
            "resort"
          ],
          "en": [
            "beach",
            "sea",
            "ocean",
            "island",
            "summer",
            "tropical",
            "caribbean",
            "maldives",
            "resort",
            "paradise"
          ]
        },
        {
          "id": "travel.mountains",
          "pt": [
            "montanha*",
            "trilha",
            "neve",
            "serra",
            "patagonia"
          ],
          "en": [
            "mountain*",
            "hiking",
            "hike",
            "snow",
            "alps",
            "patagonia",
            "cabin",
            "glacier"
          ]
        },
        {
          "id": "travel.cities",
          "pt": [
            "paris",
            "nova york",
            "toquio",
            "londres",
            "roma",
            "europa",
            "japao",
            "bali",
            "dubai",
            "italia",
            "grecia",
            "santorini",
            "lisboa",
            "portugal",
            "istambul"
          ],
          "en": [
            "paris",
            "new york",
            "tokyo",
            "london",
            "rome",
            "europe",
            "japan",
            "bali",
            "dubai",
            "italy",
            "greece",
            "santorini",
            "lisbon",
            "portugal",
            "istanbul"
          ]
        },
        {
          "id": "travel.adventure",
          "pt": [
            "aventura*",
            "mochil*",
            "explorar",
            "viagem dos sonhos",
            "destino*",
            "cruzeiro",
            "safari",
            "pousada",
            "hotel"
          ],
          "en": [
            "adventure*",
            "backpack*",
            "dream destination",
            "destination*",
            "cruise",
            "safari",
            "road trip",
            "hotel"
          ]
        },
        {
          "id": "travel.abroad",
          "pt": [
            "passaporte",
            "aviao",
            "aeroporto",
            "mala pronta",
            "intercambio no exterior",
            "morar fora",
            "visto"
          ],
          "en": [
            "passport",
            "flight",
            "airport",
            "suitcase",
            "luggage",
            "study abroad",
            "visa",
            "plane"
          ]
        }
      ]
    },
    {
      "area": "self_care",
      "pt": [
        "autocuidado",
        "cuidar de mim",
        "cuidado comigo",
        "me cuidar",
        "cuide de voce",
        "hora de se cuidar",
        "tempo para mim",
        "beleza"
      ],
      "en": [
        "self care",
        "selfcare",
        "self care sunday",
        "glow up",
        "beauty routine",
        "natural beauty",
        "take care of yourself",
        "taking care of myself"
      ],
      "subtemas": [
        {
          "id": "self_care.skincare",
          "pt": [
            "skincare",
            "pele",
            "cuidar da pele",
            "cuidados com a pele",
            "rotina de pele",
            "limpeza de pele",
            "protetor solar",
            "hidratante",
            "creme hidratante",
            "mascara facial"
          ],
          "en": [
            "skincare",
            "skin",
            "skin care",
            "sunscreen",
            "spf",
            "moisturizer",
            "face mask",
            "serum",
            "cleanser",
            "glowing skin",
            "healthy skin"
          ]
        },
        {
          "id": "self_care.hair",
          "pt": [
            "cabelo*",
            "cachos",
            "cachead*",
            "trancas",
            "penteado*",
            "cabeleireir*",
            "salao de beleza",
            "cronograma capilar",
            "unha*",
            "esmalte*",
            "manicure"
          ],
          "en": [
            "hair",
            "hairstyle*",
            "haircut*",
            "hair care",
            "good hair day",
            "curls",
            "curly",
            "braid*",
            "nails",
            "nail art",
            "nail polish",
            "manicure"
          ]
        },
        {
          "id": "self_care.style",
          "pt": [
            "look do dia",
            "meu look",
            "meu estilo",
            "com estilo",
            "moda",
            "guarda roupa",
            "closet",
            "roupa nova",
            "sapato*",
            "joias",
            "perfume*",
            "maquiagem",
            "batom"
          ],
          "en": [
            "outfit*",
            "ootd",
            "wardrobe",
            "closet",
            "style",
            "fashion",
            "high heels",
            "handbag*",
            "jewelry",
            "perfume",
            "makeup",
            "lipstick"
          ]
        },
        {
          "id": "self_care.ritual",
          "pt": [
            "spa",
            "dia de spa",
            "banheira",
            "banho quente",
            "banho relaxante",
            "banho de espuma",
            "massagem",
            "escalda pes",
            "velas aromaticas",
            "tempo so meu",
            "momento so meu",
            "me mimar"
          ],
          "en": [
            "spa",
            "spa day",
            "spa night",
            "bath",
            "bubble bath",
            "bathtub",
            "massage",
            "candles",
            "pamper*",
            "treat yourself",
            "me time",
            "alone time",
            "time for myself"
          ]
        },
        {
          "id": "self_care.selflove",
          "pt": [
            "amor proprio",
            "me amo",
            "eu me amo",
            "autoestima",
            "me valorizo",
            "me aceito",
            "me escolho",
            "me respeito",
            "gosto de mim",
            "sou suficiente",
            "voce e suficiente",
            "ame se",
            "se ame mais",
            "se ame primeiro"
          ],
          "en": [
            "self love",
            "selflove",
            "love yourself",
            "love myself",
            "self worth",
            "self esteem",
            "i am enough",
            "you are enough",
            "choose yourself",
            "put yourself first",
            "be kind to yourself",
            "be gentle with yourself"
          ]
        }
      ]
    },
    {
      "area": "family",
      "pt": [
        "familia",
        "familiar*",
        "familia unida",
        "tempo em familia"
      ],
      "en": [
        "family",
        "families",
        "family time"
      ],
      "subtemas": [
        {
          "id": "family.children",
          "pt": [
            "filho*",
            "filha*",
            "crianca*",
            "mae de",
            "filhos"
          ],
          "en": [
            "kid",
            "kids",
            "child",
            "children",
            "son",
            "daughter",
            "mom life"
          ]
        },
        {
          "id": "family.gathering",
          "pt": [
            "reuniao de familia",
            "almoco de domingo",
            "natal",
            "momento em familia",
            "tempo em familia",
            "familia reunida"
          ],
          "en": [
            "reunion",
            "sunday lunch",
            "christmas",
            "family time",
            "family dinner",
            "family photo*"
          ]
        },
        {
          "id": "family.play",
          "pt": [
            "brincar",
            "brincadeira*",
            "parquinho"
          ],
          "en": [
            "playtime",
            "playground"
          ]
        },
        {
          "id": "family.care",
          "pt": [
            "meus pais",
            "avo",
            "avos",
            "mae",
            "pai",
            "irma",
            "irmao",
            "sobrinh*"
          ],
          "en": [
            "parents",
            "grandma",
            "grandpa",
            "grandparents",
            "mom",
            "mother",
            "dad",
            "father",
            "sister",
            "brother"
          ]
        },
        {
          "id": "family.baby",
          "pt": [
            "bebe",
            "maternidade",
            "gravidez",
            "gravida",
            "bebes",
            "cha de bebe",
            "recem nascido"
          ],
          "en": [
            "baby",
            "babies",
            "motherhood",
            "pregnan*",
            "newborn",
            "baby shower",
            "mom to be"
          ]
        },
        {
          "id": "family.dogs",
          "pt": [
            "cachorr*",
            "pet",
            "filhote*",
            "bicho de estimacao"
          ],
          "en": [
            "dog",
            "dogs",
            "puppy",
            "puppies",
            "pet",
            "pets",
            "dog mom"
          ]
        },
        {
          "id": "family.cats",
          "pt": [
            "gatinho*",
            "gatinha*",
            "mae de gato"
          ],
          "en": [
            "kitten*",
            "cat",
            "cats",
            "cat mom"
          ]
        },
        {
          "id": "family.friends",
          "pt": [
            "amig*",
            "amizade*",
            "encontro de amigas",
            "melhores amigas",
            "brunch",
            "happy hour",
            "churrasco",
            "brinde",
            "vinho",
            "risada*"
          ],
          "en": [
            "friend*",
            "friendship*",
            "best friends",
            "good friends",
            "girls night",
            "brunch",
            "happy hour",
            "bbq",
            "wine night",
            "cheers",
            "laugh*"
          ]
        }
      ]
    },
    {
      "area": "home",
      "pt": [
        "lar",
        "minha casa",
        "casa dos sonhos",
        "meu lar"
      ],
      "en": [
        "my home",
        "dream home",
        "sweet home"
      ],
      "subtemas": [
        {
          "id": "home.own_home",
          "pt": [
            "casa propria",
            "casa dos sonhos",
            "apartamento",
            "imovel",
            "minha casa"
          ],
          "en": [
            "dream home",
            "dream house",
            "apartment",
            "new home",
            "real estate",
            "my home",
            "first home",
            "keys to"
          ]
        },
        {
          "id": "home.decor",
          "pt": [
            "decoracao",
            "decor",
            "sala de estar",
            "quarto",
            "cozinha",
            "aconchego",
            "aconchegante",
            "varanda",
            "banheiro",
            "cortina*",
            "sala"
          ],
          "en": [
            "decor",
            "living room",
            "bedroom",
            "kitchen",
            "furniture",
            "balcony",
            "bathroom",
            "boho",
            "scandinavian"
          ]
        },
        {
          "id": "home.garden",
          "pt": [
            "jardim",
            "plantas",
            "horta",
            "quintal"
          ],
          "en": [
            "garden*",
            "plants",
            "houseplant*",
            "backyard",
            "herb garden"
          ]
        },
        {
          "id": "home.order",
          "pt": [
            "organiza*",
            "limpeza",
            "arrumar",
            "minimalis*",
            "faxina"
          ],
          "en": [
            "organiz*",
            "declutter*",
            "tidy",
            "cleaning",
            "minimalis*"
          ]
        },
        {
          "id": "home.renovation",
          "pt": [
            "mudanca",
            "reforma*",
            "casa nova",
            "obra"
          ],
          "en": [
            "renovat*",
            "remodel*",
            "moving day",
            "makeover"
          ]
        }
      ]
    },
    {
      "area": "studies",
      "pt": [
        "estudos",
        "estudar",
        "estudo",
        "aprendizado constante",
        "vida de estudante"
      ],
      "en": [
        "studies",
        "studying",
        "study*",
        "student life",
        "lifelong learning"
      ],
      "subtemas": [
        {
          "id": "studies.languages",
          "pt": [
            "idioma*",
            "lingua estrangeira",
            "ingles",
            "espanhol",
            "frances",
            "italiano",
            "alemao",
            "japones",
            "coreano",
            "mandarim",
            "vocabulario",
            "gramatica",
            "fluencia",
            "fluente",
            "bilingue",
            "intercambio",
            "aprender ingles",
            "falar ingles",
            "traducao"
          ],
          "en": [
            "language*",
            "english",
            "spanish",
            "french",
            "italian",
            "german",
            "japanese",
            "korean",
            "mandarin",
            "vocabulary",
            "grammar",
            "fluent",
            "fluency",
            "bilingual",
            "learn english",
            "speak english",
            "translation",
            "word of the day"
          ]
        },
        {
          "id": "studies.reading",
          "pt": [
            "ler",
            "leitura",
            "livro*",
            "ler mais",
            "lista de leitura",
            "kindle",
            "ebook*",
            "romance*",
            "clube do livro",
            "audiolivro",
            "leitor*",
            "capitulo*"
          ],
          "en": [
            "reading",
            "books",
            "reading list",
            "bookworm",
            "bookish",
            "kindle",
            "ebook*",
            "novel*",
            "book club",
            "audiobook*",
            "reader",
            "chapter*"
          ]
        },
        {
          "id": "studies.course",
          "pt": [
            "estud*",
            "curso*",
            "faculdade",
            "universidade",
            "diploma",
            "formatura",
            "graduacao",
            "tcc",
            "mestrado",
            "doutorado",
            "mba",
            "resumo*",
            "anotacoes de aula",
            "volta as aulas",
            "caderno de estudo",
            "campus"
          ],
          "en": [
            "study*",
            "student*",
            "course*",
            "college",
            "university",
            "degree",
            "graduat*",
            "thesis",
            "masters",
            "phd",
            "mba",
            "study notes",
            "study session",
            "back to school",
            "campus",
            "flashcard*",
            "highlighter"
          ]
        },
        {
          "id": "studies.exams",
          "pt": [
            "prova*",
            "simulado*",
            "concurso*",
            "vestibular",
            "enem",
            "edital",
            "aprovad*",
            "gabarito",
            "questoes",
            "revisao para a prova"
          ],
          "en": [
            "exam*",
            "mock exam",
            "exam prep",
            "study for the exam",
            "pass the exam",
            "bar exam",
            "entrance exam",
            "toefl",
            "ielts",
            "sat prep"
          ]
        }
      ]
    },
    {
      "area": "spirituality",
      "pt": [
        "espiritual*",
        "alma",
        "universo",
        "intuicao",
        "manifest*",
        "vibracao",
        "astrologia",
        "tarot"
      ],
      "en": [
        "spiritual*",
        "soul",
        "universe",
        "intuition",
        "manifest*",
        "high vibe*",
        "vibration",
        "astrology",
        "tarot"
      ],
      "subtemas": [
        {
          "id": "spirituality.meditation",
          "pt": [
            "medit*",
            "mindfulness",
            "respirar",
            "respiracao"
          ],
          "en": [
            "meditat*",
            "mindful*",
            "breathe",
            "breathwork",
            "mind body soul"
          ]
        },
        {
          "id": "spirituality.nature",
          "pt": [
            "natureza",
            "floresta",
            "lua",
            "mae terra",
            "lua cheia",
            "lua nova",
            "cristais",
            "astrologia",
            "tarot",
            "incenso",
            "ritual"
          ],
          "en": [
            "nature",
            "forest",
            "moon",
            "mother earth",
            "full moon",
            "new moon",
            "crystals",
            "astrology",
            "tarot",
            "zodiac",
            "incense",
            "ritual"
          ]
        },
        {
          "id": "spirituality.gratitude",
          "pt": [
            "gratidao",
            "grata",
            "grato",
            "agradec*",
            "abencoad*"
          ],
          "en": [
            "grateful",
            "gratitude",
            "thankful",
            "blessed",
            "blessing*"
          ]
        },
        {
          "id": "spirituality.yoga",
          "pt": [
            "yoga",
            "ioga",
            "namaste",
            "chakra*"
          ],
          "en": [
            "yoga",
            "namaste",
            "chakra*"
          ]
        },
        {
          "id": "spirituality.faith",
          "pt": [
            "fe",
            "deus",
            "oracao",
            "orar",
            "igreja",
            "jesus",
            "biblia",
            "salmo*",
            "divino"
          ],
          "en": [
            "faith",
            "god",
            "pray",
            "prayer*",
            "church",
            "jesus",
            "bible",
            "psalm*",
            "divine"
          ]
        },
        {
          "id": "spirituality.calm",
          "pt": [
            "paz",
            "paz interior",
            "mente em paz",
            "mente calma",
            "mais calma",
            "com calma",
            "tenha calma",
            "acalmar",
            "serenidade",
            "leveza",
            "emocoes",
            "um dia de cada vez",
            "deixar ir"
          ],
          "en": [
            "peace",
            "inner peace",
            "peace of mind",
            "calm mind",
            "stay calm",
            "be calm",
            "calmness",
            "serenity",
            "let go",
            "let it go",
            "one day at a time",
            "emotions",
            "feelings"
          ]
        },
        {
          "id": "spirituality.purpose",
          "pt": [
            "proposito",
            "meu proposito",
            "minha missao",
            "sentido da vida",
            "fazer o bem",
            "faca o bem",
            "ajudar pessoas",
            "ajudar o proximo",
            "fazer a diferenca",
            "faca a diferenca",
            "voluntari*",
            "gentileza",
            "solidariedade"
          ],
          "en": [
            "purpose",
            "my purpose",
            "life purpose",
            "my calling",
            "your calling",
            "my mission",
            "make a difference",
            "volunteer*",
            "give back",
            "giving back",
            "help others",
            "helping others",
            "kindness"
          ]
        }
      ]
    },
    {
      "area": "personal_growth",
      "pt": [
        "crescimento",
        "evoluir",
        "evolucao",
        "melhor versao",
        "autoconhecimento"
      ],
      "en": [
        "growth",
        "best version",
        "self improvement",
        "level up"
      ],
      "subtemas": [
        {
          "id": "personal_growth.reading",
          "pt": [
            "autoajuda",
            "caderno de reflexoes"
          ],
          "en": [
            "self help",
            "reflection journal"
          ]
        },
        {
          "id": "personal_growth.discipline",
          "pt": [
            "disciplina",
            "rotina",
            "habito*",
            "constancia",
            "acordar cedo",
            "consistencia",
            "organizacao pessoal",
            "rotina matinal"
          ],
          "en": [
            "discipline",
            "routine*",
            "habit*",
            "consistency",
            "consistent",
            "planner",
            "wake up early",
            "morning routine",
            "5am",
            "self development",
            "journal*",
            "daily habits"
          ]
        },
        {
          "id": "personal_growth.skills",
          "pt": [
            "aprender",
            "habilidade*",
            "aprendizado",
            "desenvolvimento pessoal"
          ],
          "en": [
            "skill*",
            "learn",
            "learning",
            "learn something new",
            "personal development"
          ]
        },
        {
          "id": "personal_growth.confidence",
          "pt": [
            "confianca",
            "autoconfianca",
            "coragem",
            "mentalidade",
            "eu consigo",
            "acredite em voce",
            "eu confio em mim",
            "mentalidade de crescimento"
          ],
          "en": [
            "confiden*",
            "courage",
            "brave",
            "mindset",
            "fearless",
            "believe in yourself",
            "believe in myself",
            "growth mindset",
            "trust yourself"
          ]
        }
      ]
    },
    {
      "area": "leisure",
      "pt": [
        "lazer",
        "hobby",
        "hobbies",
        "divertir"
      ],
      "en": [
        "leisure",
        "hobby",
        "hobbies",
        "have fun"
      ],
      "subtemas": [
        {
          "id": "leisure.creativity",
          "pt": [
            "arte",
            "criativ*",
            "pintar",
            "pintura",
            "desenh*",
            "escrever",
            "artesanato",
            "ceramica",
            "bordado",
            "croche",
            "tricot"
          ],
          "en": [
            "art",
            "artist",
            "creativ*",
            "painting",
            "paint",
            "drawing",
            "draw",
            "writing",
            "craft*",
            "pottery",
            "ceramic*",
            "embroider*",
            "crochet",
            "knit*"
          ]
        },
        {
          "id": "leisure.music",
          "pt": [
            "musica",
            "cantar",
            "violao",
            "piano"
          ],
          "en": [
            "music",
            "sing",
            "singing",
            "song",
            "songs",
            "guitar",
            "piano"
          ]
        },
        {
          "id": "leisure.outdoors",
          "pt": [
            "ar livre",
            "piquenique",
            "acampar",
            "passeio",
            "bicicleta",
            "skate",
            "patins",
            "surf"
          ],
          "en": [
            "outdoors",
            "picnic",
            "camping",
            "bike*",
            "cycling",
            "skate*",
            "surf*"
          ]
        },
        {
          "id": "leisure.cooking",
          "pt": [
            "cozinhar",
            "culinaria",
            "confeitaria",
            "receitas"
          ],
          "en": [
            "cooking",
            "baking",
            "recipe*",
            "homemade"
          ]
        },
        {
          "id": "leisure.dance",
          "pt": [
            "danca",
            "dancar",
            "bale",
            "bailarina"
          ],
          "en": [
            "dance",
            "dancing",
            "ballet",
            "ballerina",
            "dancer"
          ]
        },
        {
          "id": "leisure.photography",
          "pt": [
            "fotografia",
            "fotografar",
            "fotografo",
            "fotografa"
          ],
          "en": [
            "photography",
            "photographer",
            "camera"
          ]
        },
        {
          "id": "leisure.fun",
          "pt": [
            "festa",
            "show de musica",
            "ir ao show",
            "noite de show",
            "ingresso*",
            "festival",
            "cinema",
            "filme*",
            "balada",
            "diversao",
            "parque de diversoes",
            "noite de jogos",
            "carnaval"
          ],
          "en": [
            "party",
            "parties",
            "concert*",
            "festival*",
            "live music",
            "movie*",
            "movie night",
            "film",
            "game night",
            "night out",
            "amusement park",
            "theme park",
            "fireworks"
          ]
        }
      ]
    }
  ]
}
"""#
}
