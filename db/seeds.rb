# db/seeds.rb

puts "=================================================="
puts "  Limpando e reiniciando base de dados SlimPen..."
puts "=================================================="

# Limpeza com segurança respeitando Foreign Keys e anexos
ActiveStorage::Attachment.destroy_all if defined?(ActiveStorage::Attachment)
ActiveStorage::Blob.destroy_all if defined?(ActiveStorage::Blob)
Address.destroy_all if defined?(Address)
Product.destroy_all
Category.destroy_all
User.destroy_all

puts "✓ Banco de dados limpo com sucesso!\n\n"

# -------------------------------------------------------------------------
# 1. USUÁRIOS
# -------------------------------------------------------------------------
puts " Criando Usuários (Admin e Clientes)..."

admin = User.create!(
  name: "Administrador SlimPen",
  email: "admin@slimpen.com",
  phone: "21999998888",
  role: :admin,
  password: "123456",
  password_confirmation: "123456"
)
puts "  ✓ Admin criado: #{admin.email} / senha: 123456"

customer1 = User.create!(
  name: "Carlos Eduardo Silva",
  email: "cliente@slimpen.com",
  phone: "21988887777",
  role: :user,
  password: "123456",
  password_confirmation: "123456"
)

customer2 = User.create!(
  name: "Mariana Costa",
  email: "mariana@exemplo.com",
  phone: "21977776666",
  role: :user,
  password: "Password@123",
  password_confirmation: "Password@123"
)
puts "  ✓ 2 Clientes criados."

# -------------------------------------------------------------------------
# 2. ENDEREÇOS DOS CLIENTES
# -------------------------------------------------------------------------
if defined?(Address)
  puts "\n Cadastrando Endereços..."

  Address.create!(
    user: customer1,
    label: "Residencial",
    recipient_name: customer1.name,
    street: "Avenida Jornalista Alberto Francisco Torres",
    number: "340",
    neighborhood: "Icaraí",
    address_detail: "Apto 802",
    zipcode: "24230-006",
    city: "Niterói",
    state: "RJ",
    default_address: true
  )

  Address.create!(
    user: customer1,
    label: "Consultório / Comercial",
    recipient_name: customer1.name,
    street: "Rua Coronel Moreira César",
    number: "160",
    neighborhood: "Icaraí",
    address_detail: "Sala 504",
    zipcode: "24230-061",
    city: "Niterói",
    state: "RJ",
    default_address: false
  )

  Address.create!(
    user: customer2,
    label: "Residencial",
    recipient_name: customer2.name,
    street: "Rua Miguel de Frias",
    number: "77",
    neighborhood: "Icaraí",
    address_detail: "Bloco B, Apto 1104",
    zipcode: "24220-008",
    city: "Niterói",
    state: "RJ",
    default_address: true
  )
  puts "  ✓ 3 endereços cadastrados."
end

# -------------------------------------------------------------------------
# 3. CATEGORIAS COM ORDENAÇÃO
# -------------------------------------------------------------------------
puts "\n Criando Categorias..."

cat_intro       = Category.create!(name: "Fase Inicial (Adaptação)", position: 1)
cat_manutencao  = Category.create!(name: "Tratamento Contínuo", position: 2)
cat_avancado    = Category.create!(name: "Dose Máxima / Avançado", position: 3)
cat_dual_action = Category.create!(name: "Dual Receptor (GIP + GLP-1)", position: 4)
cat_kits        = Category.create!(name: "Kits & Protocolos Trimestrais", position: 5)
cat_acessorios  = Category.create!(name: "Acessórios & Cadeia de Frio", position: 6)

puts "  ✓ #{Category.count} categorias criadas."

# -------------------------------------------------------------------------
# 4. CATÁLOGO COMPLETO DE PRODUTOS
# -------------------------------------------------------------------------
puts "\n Cadastrando Produtos da SlimPen..."

catalog_data = [
  # Categoria 1: Fase Inicial
  {
    name: "SlimPen Starter 0.25mg Dose Inicial",
    category: cat_intro,
    sku: "SP-INIT-025",
    description: "Caneta aplicadora microcalibrada para o primeiro mês de tratamento. Proporciona adaptação metabólica suave com controle precoce de saciedade e redução de apetite.",
    price: 289.90,
    promo_price: 249.90,
    on_sale: true,
    published: true,
    stock_quantity: 45
  },
  {
    name: "SlimPen Adapt 0.50mg Dose de Transição",
    category: cat_intro,
    sku: "SP-INIT-050",
    description: "Segunda etapa do protocolo gradual. Consolida o controle glicêmico e amplifica a regulação do esvaziamento gástrico.",
    price: 329.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 35
  },
  {
    name: "SlimPen Gentle Start 0.25mg Sensível",
    category: cat_intro,
    sku: "SP-INIT-GEN025",
    description: "Edição especial com sistema de injeção ultralenta desenvolvida para pacientes com sensibilidade inicial.",
    price: 299.90,
    promo_price: 269.90,
    on_sale: true,
    published: true,
    stock_quantity: 20
  },
  {
    name: "SlimPen MicroDose 0.35mg Especial",
    category: cat_intro,
    sku: "SP-INIT-035",
    description: "Dosagem intermediária para pacientes que necessitam de progressão mais fracionada entre a fase inicial e a dose de 0.50mg.",
    price: 319.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 18
  },

  # Categoria 2: Tratamento Contínuo
  {
    name: "SlimPen Pro Balance 1.0mg Regular",
    category: cat_manutencao,
    sku: "SP-BAL-100",
    description: "Dose de manutenção contínua e equilíbrio metabólico. Sistema de clique sonoro de alta precisão para controle exato de cada dose.",
    price: 399.90,
    promo_price: 349.90,
    on_sale: true,
    published: true,
    stock_quantity: 60
  },
  {
    name: "SlimPen Direct Control 1.7mg Intensivo",
    category: cat_manutencao,
    sku: "SP-DIR-170",
    description: "Formulação potente com liberação constante de 7 dias. Ideal para a fase ativa de queima de gordura e reprogramação de rotina alimentar.",
    price: 459.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 28
  },
  {
    name: "SlimPen Active Steady 1.25mg",
    category: cat_manutencao,
    sku: "SP-ACT-125",
    description: "Equilíbrio entre resposta sustentada e tolerabilidade prolongada em protocolos contínuos.",
    price: 419.90,
    promo_price: 379.90,
    on_sale: true,
    published: true,
    stock_quantity: 22
  },
  {
    name: "SlimPen Flow Constant 1.5mg",
    category: cat_manutencao,
    sku: "SP-FLW-150",
    description: "Mecanismo patenteado de fluxo estável anti-desperdício com cartucho de vidro de grau farmacêutico.",
    price: 439.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 15
  },

  # Categoria 3: Dose Máxima
  {
    name: "SlimPen Ultra Max 2.4mg Potência Máxima",
    category: cat_avancado,
    sku: "SP-ULTRA-240",
    description: "Dose máxima terapêutica recomendada para máxima eficácia no emagrecimento clínico e manutenção sustentável de longo prazo.",
    price: 549.90,
    promo_price: 489.90,
    on_sale: true,
    published: true,
    stock_quantity: 25
  },
  {
    name: "SlimPen Peak Performance 2.0mg",
    category: cat_avancado,
    sku: "SP-PEAK-200",
    description: "Dosagem clínica elevada para pacientes em fases avançadas de estabilização corporal.",
    price: 499.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 19
  },
  {
    name: "SlimPen Clinical Titan 2.4mg Black Edition",
    category: cat_avancado,
    sku: "SP-TITAN-240",
    description: "Edição comemorativa com acabamento em liga de alumínio escovado e estojo térmico incluso.",
    price: 599.90,
    promo_price: 529.90,
    on_sale: true,
    published: true,
    stock_quantity: 12
  },

  # Categoria 4: Dual Receptor (GIP + GLP-1)
  {
    name: "SlimPen DuoAction Dual Target 2.5mg",
    category: cat_dual_action,
    sku: "SP-DUO-025",
    description: "Tecnologia de dupla estimulação nos receptores GLP-1 e GIP. Otimiza o metabolismo lipídico e potencializa o gasto energético basal.",
    price: 649.90,
    promo_price: 589.90,
    on_sale: true,
    published: true,
    stock_quantity: 30
  },
  {
    name: "SlimPen DuoAction Pro 5.0mg",
    category: cat_dual_action,
    sku: "SP-DUO-050",
    description: "Segunda dosagem da linha de duplo receptor. Excelente resposta em perda ponderal e controle glicêmico.",
    price: 749.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 14
  },
  {
    name: "SlimPen DuoAction Ultra 7.5mg",
    category: cat_dual_action,
    sku: "SP-DUO-075",
    description: "Dose de alta performance metabólica para protocolos supervisionados de queima acelerada.",
    price: 849.90,
    promo_price: 769.90,
    on_sale: true,
    published: true,
    stock_quantity: 8
  },

  # Categoria 5: Kits e Protocolos
  {
    name: "Protocolo SlimPen Trimestral (0.25mg + 0.50mg + 1.0mg)",
    category: cat_kits,
    sku: "SP-KIT-TRIMESTRAL",
    description: "Tratamento completo para 90 dias com progressão gradual recomendada. Acompanha bolsa térmica de transporte com isolamento e gel refrigerante.",
    price: 999.90,
    promo_price: 849.90,
    on_sale: true,
    published: true,
    stock_quantity: 20
  },
  {
    name: "Kit Duplo SlimPen Manutenção 1.0mg (2 Unidades)",
    category: cat_kits,
    sku: "SP-KIT-DUP100",
    description: "2 canetas SlimPen 1.0mg + 100 agulhas ultrafinas 32G com economia garantida.",
    price: 749.90,
    promo_price: 659.90,
    on_sale: true,
    published: true,
    stock_quantity: 16
  },
  {
    name: "Kit Semestral SlimPen Evolution (6 Meses)",
    category: cat_kits,
    sku: "SP-KIT-SEM6M",
    description: "Plano estendido de 24 semanas com doses progressivas e suporte com estojo rígido anti-impacto.",
    price: 1890.00,
    promo_price: 1599.00,
    on_sale: true,
    published: true,
    stock_quantity: 10
  },
  {
    name: "Pack Casal SlimPen Start Care",
    category: cat_kits,
    sku: "SP-KIT-COUPLE",
    description: "2 canetas de dosagem inicial 0.25mg + 2 caixas de agulhas e 200 lenços antissépticos com álcool isopropílico 70%.",
    price: 589.90,
    promo_price: 499.90,
    on_sale: true,
    published: true,
    stock_quantity: 15
  },

  # Categoria 6: Acessórios & Cadeia de Frio
  {
    name: "Agulhas Ultrafinas 32G 4mm (Caixa com 100 unidades)",
    category: cat_acessorios,
    sku: "SP-ACC-NDL100",
    description: "Agulhas estéreis siliconadas com bisel trifacetado de corte a laser para aplicação indolor e suave.",
    price: 79.90,
    promo_price: 59.90,
    on_sale: true,
    published: true,
    stock_quantity: 120
  },
  {
    name: "Estojo Térmico SlimPen Pro Cold (Cadeia de Frio 14h)",
    category: cat_acessorios,
    sku: "SP-ACC-CASE01",
    description: "Bolsa térmica em neoprene selado de grau médico com termômetro digital embutido. Garante estabilidade térmica entre 2°C e 8°C.",
    price: 149.90,
    promo_price: 119.90,
    on_sale: true,
    published: true,
    stock_quantity: 40
  },
  {
    name: "Lenços Antissépticos com Álcool Isopropílico 70% (200 sachês)",
    category: cat_acessorios,
    sku: "SP-ACC-SWAB200",
    description: "Sachês individuais herméticos para assepsia rápida do local de aplicação e do topo do cartucho.",
    price: 34.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 85
  },
  {
    name: "Descarte Seguro Coletor Perfurocortante 1.5L",
    category: cat_acessorios,
    sku: "SP-ACC-SHARPS",
    description: "Recipiente rígido de polipropileno com trava de segurança para descarte responsável de agulhas usadas.",
    price: 29.90,
    promo_price: 19.90,
    on_sale: true,
    published: true,
    stock_quantity: 50
  },
  {
    name: "Gel Térmico Reutilizável de Alta Densidade (Par Extra)",
    category: cat_acessorios,
    sku: "SP-ACC-GELPAD",
    description: "Blocos de gel polímero de longa conservação térmica compatíveis com todos os estojos SlimPen.",
    price: 39.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 65
  },

  # Item esgotado para teste de badge 'Esgotado'
  {
    name: "SlimPen Special Reserve 3.0mg Edição Limitada",
    category: cat_avancado,
    sku: "SP-RES-300",
    description: "Lote especial comemorativo com dosagem intensiva de rápida absorção. Temporariamente sem estoque de reposição.",
    price: 599.90,
    promo_price: nil,
    on_sale: false,
    published: true,
    stock_quantity: 0
  }
]

catalog_data.each do |data|
  Product.create!(data)
end

puts "  ✓ #{Product.count} produtos cadastrados com sucesso!"

puts "\n=================================================="
puts "  SEEDS EXECUTADOS COM SUCESSO!"
puts "=================================================="
puts "  Total de Categorias: #{Category.count}"
puts "  Total de Produtos:   #{Product.count}"
puts "  Total de Usuários:   #{User.count}"
puts "  Total de Endereços:  #{defined?(Address) ? Address.count : 0}"
puts "=================================================="