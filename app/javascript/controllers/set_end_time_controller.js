import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["clockOut"];

  updateEndTime(event) {
    const clockInValue = event.target.value; // Get the raw value from the input field
    const clockInTime = this.parseDateTime(clockInValue); // Parse the value into a Date object

    if (!isNaN(clockInTime.getTime())) {
      // Add 1 hours (60 minutes) to the clock_in time
      const clockOutTime = new Date(clockInTime.getTime() + 60 * 60 * 1000);
      // Format the clock_out time to match the `datetime-local` input format (YYYY-MM-DDTHH:MM)
      this.clockOutTarget.value = this.formatDateTimeLocal(clockOutTime);
    } else {
      this.clockOutTarget.value = ""; // Clear clock_out if input is invalid
    }
  }

  // Helper method to parse datetime values from the input field
  parseDateTime(value) {
    // Android format: "2025/03/10, 10:30"
    if (value.includes("/") && value.includes(",")) {
      const [datePart, timePart] = value.split(",");
      const [year, month, day] = datePart.split("/");
      const [hours, minutes] = timePart.trim().split(":");
      return new Date(`${year}-${month}-${day}T${hours}:${minutes}`);
    }

    // iOS format: "09 Mar 2025 at 10:30"
    if (value.includes(" at ")) {
      const [datePart, timePart] = value.split(" at ");
      return new Date(datePart + " " + timePart);
    }

    // Fallback: Try parsing directly (e.g., if the browser uses a different format)
    return new Date(value);
  }

  // Helper method to format a Date object into the `datetime-local` input format
  formatDateTimeLocal(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0"); // Months are 0-indexed
    const day = String(date.getDate()).padStart(2, "0");
    const hours = String(date.getHours()).padStart(2, "0");
    const minutes = String(date.getMinutes()).padStart(2, "0");

    return `${year}-${month}-${day}T${hours}:${minutes}`;
  }
}
