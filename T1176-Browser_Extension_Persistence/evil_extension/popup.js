chrome.storage.local.get(["harvested","forms","last_beacon"], (d) => {
  const total = ((d.harvested||[]).length) + ((d.forms||[]).length);
  document.getElementById("harvest_count").textContent = "🔍 Events captured: " + total;
  if (d.last_beacon) {
    const ago = Math.round((Date.now() - d.last_beacon)/1000);
    document.getElementById("beacon_status").textContent = "📡 Last beacon: " + ago + "s ago";
  }
});
