import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    latitude: Number,
    longitude: Number
  }

  connect() {
    // 保存済みの緯度・経度があれば使用する
    // なければ東京駅を初期位置にする
    const lat = this.hasLatitudeValue ? this.latitudeValue : 35.6812
    const lng = this.hasLongitudeValue ? this.longitudeValue : 139.7671

    // 地図を作成
    this.map = L.map(this.element)
    this.map.setView([lat, lng], 13)

    // OpenStreetMapを読み込む
    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: '&copy; OpenStreetMap'
    }).addTo(this.map)

    // マーカーを設置
    this.marker = L.marker([lat, lng], {
      draggable: !this.hasLatitudeValue
    }).addTo(this.map)

    // 新規投稿画面の場合だけ、位置情報を更新する
    if (!this.hasLatitudeValue) {
      this.updatePosition()

      this.marker.on("dragend", () => {
        this.updatePosition()
      })

      // 検索ボタンがある場合だけイベントを設定
      this.searchButton = document.getElementById("search-button")

      this.searchButton?.addEventListener("click", this.searchHandler = () => {
        this.searchPlace()
      })
    }
  }

  // 緯度・経度を更新する
  updatePosition() {
    const position = this.marker.getLatLng()

    document.getElementById("latitude").textContent = position.lat
    document.getElementById("longitude").textContent = position.lng

    document.getElementById("latitude-input").value = position.lat
    document.getElementById("longitude-input").value = position.lng
  }

  // 場所を検索する
  async searchPlace() {
    const keyword = document.getElementById("place-search").value

    if (!keyword) {
      alert("場所を入力してください")
      return
    }

    const url = `https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(keyword)}&limit=1`

    try {
      const response = await fetch(url)
      const data = await response.json()

      if (data.length === 0) {
        alert("場所が見つかりませんでした")
        return
      }

      const lat = Number(data[0].lat)
      const lng = Number(data[0].lon)

      this.map.setView([lat, lng], 16)
      this.marker.setLatLng([lat, lng])
      this.updatePosition()

    } catch (error) {
      alert("検索に失敗しました")
      console.error(error)
    }
  }

  disconnect() {
    this.searchButton?.removeEventListener("click", this.searchHandler)
    this.map?.remove()
  }
}