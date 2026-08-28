# config/initializers/pagy.rb
require 'pagy/extras/overflow'
require 'pagy/extras/metadata'
require 'pagy/extras/items'

# Tratamento para quando o usuário acessa uma página inexistente (ex: page=999)
# Redireciona de forma suave para a última página válida
Pagy::DEFAULT[:overflow] = :last_page

# Quantidade padrão de itens por página no catálogo
Pagy::DEFAULT[:items] = 12

# Limite máximo caso o usuário tente manipular o parâmetro ?items=1000 via URL
Pagy::DEFAULT[:max_items] = 48
