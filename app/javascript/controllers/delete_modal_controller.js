import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay", "title", "image", "name", "price", "dates", "guests", "reservationFields", "form"]

  open(event) {
    const btn = event.currentTarget
    const type = btn.dataset.type

    this.formTarget.action = btn.dataset.url
    this.imageTarget.src = btn.dataset.image
    this.nameTarget.textContent = btn.dataset.name
    this.priceTarget.textContent = btn.dataset.price

    if (type === "reservation") {
      this.titleTarget.textContent = "以下の予約を削除しますか？"
      this.datesTarget.textContent = `${btn.dataset.checkin} 〜 ${btn.dataset.checkout}`
      this.guestsTarget.textContent = `${btn.dataset.guests}人`
      this.reservationFieldsTarget.style.display = "block"
    } else {
      this.titleTarget.textContent = "以下の施設を削除しますか？"
      this.reservationFieldsTarget.style.display = "none"
    }

    this.overlayTarget.style.display = "flex"
  }

  close() {
    this.overlayTarget.style.display = "none"
  }
}
