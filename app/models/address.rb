# app/models/address.rb
class Address < ApplicationRecord
  BRAZILIAN_STATES = %w[
    AC AL AP AM BA CE DF ES GO MA MT MS MG PA PB PR PE PI RJ RN RS RO RR SC SP SE TO
  ].freeze

  CEP_REGEX = /\A\d{5}-?\d{3}\z/

  belongs_to :user

  # Callbacks
  before_validation :normalize_data
  before_save :handle_default_address_switch

  # Validações de Presença
  validates :recipient_name, :street, :number, :neighborhood, :city, presence: true
  validates :recipient_name, length: { minimum: 2, maximum: 120 }
  validates :street, length: { maximum: 150 }
  validates :number, length: { maximum: 20 }
  validates :neighborhood, length: { maximum: 80 }
  validates :city, length: { maximum: 80 }

  # Validação de CEP Brasileiro
  validates :zipcode, presence: true, format: {
    with: CEP_REGEX,
    message: "deve estar no formato 00000-000 ou 00000000"
  }

  # Validação de UF Brasileira
  validates :state, presence: true, inclusion: {
    in: BRAZILIAN_STATES,
    message: "%{value} não é uma UF válida do Brasil"
  }

  # Scopes
  scope :ordered, -> { order(default_address: :desc, created_at: :desc) }
  scope :defaults, -> { where(default_address: true) }

  # Métodos Utilitários
  def formatted_zipcode
    return zipcode if zipcode.blank?
    clean_cep = zipcode.gsub(/\D/, "")
    clean_cep.size == 8 ? "#{clean_cep[0..4]}-#{clean_cep[5..7]}" : zipcode
  end

  def full_address
    parts = ["#{street}, #{number}"]
    parts << address_detail if address_detail.present?
    parts << neighborhood
    parts << "#{city} - #{state}"
    parts << "CEP: #{formatted_zipcode}"
    parts.join(", ")
  end

  private

  def normalize_data
    self.state = state.to_s.strip.upcase if state.present?
    self.zipcode = formatted_zipcode if zipcode.present? && zipcode.match?(CEP_REGEX)
    self.recipient_name = recipient_name.to_s.strip
    self.street = street.to_s.strip
    self.neighborhood = neighborhood.to_s.strip
    self.city = city.to_s.strip
  end

  def handle_default_address_switch
    # Se for o primeiro endereço do usuário, obrigatoriamente será o padrão
    if user.present? && user.addresses.where.not(id: id).empty?
      self.default_address = true
    end

    # Se este endereço estiver sendo marcado como padrão, desmarca todos os outros do mesmo usuário
    if default_address? && default_address_changed?
      user.addresses.where.not(id: id).update_all(default_address: false)
    end
  end
end
