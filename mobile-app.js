// Mobile App for Protest Incident Reporting
class IncidentReporter {
    constructor() {
        this.apiBase = 'http://localhost:8080/api/v3';
        this.currentLocation = null;
        this.init();
    }

    init() {
        this.setupEventListeners();
        this.requestLocationPermission();
    }

    setupEventListeners() {
        document.getElementById('emergency-btn').addEventListener('click', () => this.quickReport('emergency'));
        document.getElementById('violence-btn').addEventListener('click', () => this.quickReport('violence'));
        document.getElementById('arrest-btn').addEventListener('click', () => this.quickReport('arrest'));
        document.getElementById('submit-report').addEventListener('click', () => this.submitDetailedReport());
    }

    async requestLocationPermission() {
        if (navigator.geolocation) {
            navigator.geolocation.watchPosition(
                position => {
                    this.currentLocation = {
                        lat: position.coords.latitude,
                        lon: position.coords.longitude
                    };
                },
                error => console.warn('Location access denied')
            );
        }
    }

    async quickReport(type) {
        if (!this.currentLocation) {
            alert('Location required for quick reports');
            return;
        }

        const report = {
            title: `${type.toUpperCase()} - Quick Report`,
            content: `Quick report of ${type} incident`,
            form_id: 1,
            type: 'report',
            status: 'published',
            values: {
                category: type,
                location: this.currentLocation,
                timestamp: new Date().toISOString(),
                quick_report: true
            }
        };

        try {
            await this.submitReport(report);
            this.showNotification('Quick report submitted successfully', 'success');
        } catch (error) {
            this.showNotification('Failed to submit report', 'error');
        }
    }

    async submitDetailedReport() {
        const form = document.getElementById('detailed-form');
        const formData = new FormData(form);
        
        const report = {
            title: formData.get('title'),
            content: formData.get('description'),
            form_id: 1,
            type: 'report',
            status: 'published',
            values: {
                category: formData.get('category'),
                location: this.currentLocation,
                reporter: formData.get('reporter'),
                contact: formData.get('contact'),
                timestamp: new Date().toISOString()
            }
        };

        try {
            await this.submitReport(report);
            this.showNotification('Detailed report submitted successfully', 'success');
            form.reset();
        } catch (error) {
            this.showNotification('Failed to submit report', 'error');
        }
    }

    async submitReport(report) {
        const response = await fetch(`${this.apiBase}/posts`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify(report)
        });

        if (!response.ok) {
            throw new Error('Submission failed');
        }

        return response.json();
    }

    showNotification(message, type) {
        const notification = document.createElement('div');
        notification.className = `notification ${type}`;
        notification.textContent = message;
        document.body.appendChild(notification);
        
        setTimeout(() => {
            notification.remove();
        }, 3000);
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    new IncidentReporter();
});