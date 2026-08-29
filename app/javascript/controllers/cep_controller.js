// Stimulus Controller para Busca de CEP
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["zipcode", "street", "neighborhood", "city", "state", "number", "feedback"]

  search() {
    const rawCep = this.zipcodeTarget.value.replace(/\D/g, "")

    if (rawCep.length !== 8) return

    this.showFeedback("Buscando endereço...", "text-emerald-400")

    fetch(`https://viacep.com.br/ws/${rawCep}/json/`)
      .then(response => response.json())
      .then(data => {
        if (data.erro) {
          this.showFeedback("CEP não localizado.", "text-rose-400")
        } else {
          this.streetTarget.value = data.logradouro || ""
          this.neighborhoodTarget.value = data.bairro || ""
          this.cityTarget.value = data.localidade || ""
          this.stateTarget.value = data.uf || ""

          this.showFeedback("Endereço preenchido com sucesso!", "text-emerald-400")
          this.numberTarget.focus()
        }
      })
      .catch(() => {
        this.showFeedback("Erro ao consultar serviço de CEP.", "text-rose-400")
      })
  }

  showFeedback(message, colorClass) {
    if (this.hasFeedbackTarget) {
      this.feedbackTarget.textContent = message
      this.feedbackTarget.className = `text-[11px] font-semibold mt-1 transition ${colorClass}`
    }
  }
}