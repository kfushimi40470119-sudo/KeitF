import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
static values = {
markers: Array
}

connect() {
// 地図を作成
this.map = L.map(this.element)

// OpenStreetMapを読み込む
L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
  attribution: '&copy; OpenStreetMap'
}).addTo(this.map)

// 投稿がない場合は東京駅を表示
if (this.markersValue.length === 0) {
  this.map.setView([35.6812, 139.7671], 13)
  return
}

const bounds = []

// 投稿ごとにマーカーを設置
this.markersValue.forEach((tweet) => {
  const lat = Number(tweet.latitude)
  const lng = Number(tweet.longitude)

  if (!Number.isFinite(lat) || !Number.isFinite(lng)) return

  const marker = L.marker([lat, lng]).addTo(this.map)

  // ポップアップの内容を作成
  const content = document.createElement("div")
  const title = document.createElement("p")
  const link = document.createElement("a")

  title.textContent = tweet.title
  link.textContent = "投稿詳細を見る"
  link.href = `/tweets/${tweet.id}`

  content.appendChild(title)
  content.appendChild(link)

  marker.bindPopup(content)

  bounds.push([lat, lng])
})

// すべてのマーカーが見えるように調整
if (bounds.length > 0) {
  this.map.fitBounds(bounds, { padding: [30, 30] })
}

}

disconnect() {
this.map?.remove()
}
}