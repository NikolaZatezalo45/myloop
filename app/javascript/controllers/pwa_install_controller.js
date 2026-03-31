import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["installButton"];

  initialize() {
    this.deferredPrompt = null; // Store the beforeinstallprompt event
  }

  connect() {
    window.addEventListener("beforeinstallprompt", this.storePrompt.bind(this));
    window.addEventListener("appinstalled", () => {
      console.log("PWA installed successfully.");
    });

    if (this.isIos()) {
      console.log("Running on iOS - manual install required.");
      this.installButtonTarget.classList.remove("d-none");
    }
  }

  storePrompt(event) {
    console.log("beforeinstallprompt fired.");
    event.preventDefault();
    this.deferredPrompt = event;
    this.installButtonTarget.classList.remove("d-none"); // Show the install button
  }

  async installApp() {
    if (this.isIos()) {
      this.showIosInstructions();
      return;
    }

    if (!this.deferredPrompt) {
      alert("The install prompt is not available on this device.");
      return;
    }

    try {
      console.log("Showing install prompt...");
      this.deferredPrompt.prompt();
      const choiceResult = await this.deferredPrompt.userChoice;

      if (choiceResult.outcome === "accepted") {
        console.log("User accepted the install prompt.");
      } else {
        console.log("User dismissed the install prompt.");
      }
    } catch (error) {
      console.error("Error showing the install prompt:", error);
    } finally {
      this.deferredPrompt = null; // Reset the prompt
    }
  }

  showIosInstructions() {
    alert(
      "To install this app on iOS:\n\n1. Open Safari.\n2. Tap the Share button (square with arrow).\n3. Select 'Add to Home Screen'.\n\nThis feature is only available in Safari."
    );
  }

  isIos() {
    const userAgent = window.navigator.userAgent.toLowerCase();
    return /iphone|ipad|ipod/.test(userAgent);
  }
}
