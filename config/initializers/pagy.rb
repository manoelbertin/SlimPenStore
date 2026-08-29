# config/initializers/pagy.rb
require 'pagy/extras/overflow'

# Configuração de redirecionamento suave para a última página caso a URL peça página inexistente
Pagy::DEFAULT[:overflow] = :last_page

# Quantidade de produtos exibidos por página no catálogo SlimPen
Pagy::DEFAULT[:limit] = 12
