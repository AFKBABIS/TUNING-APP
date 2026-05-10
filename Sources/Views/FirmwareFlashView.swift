import SwiftUI

struct FirmwareFlashView: View {
    @ObservedObject var ble: BLEService
    @State private var flashing = false
    @State private var progress: Double = 0.0
    @State private var statusMessage = "Bereit zum Flashen"

    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "cpu")
                .font(.system(size: 100))
                .foregroundColor(.blue)

            VStack(alignment: .leading, spacing: 10) {
                Text("Firmware-Update")
                    .font(.title)
                    .bold()
                Text("Wähle eine Firmware-Datei aus, um deinen Segway F2 Pro zu tunen. Das Flashen von inoffizieller Software kann die Garantie ungültig machen.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()

            if flashing {
                VStack {
                    ProgressView(value: progress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle())
                    Text("\(Int(progress * 100))%")
                    Text(statusMessage)
                        .font(.caption)
                }
                .padding()
            } else {
                Button(action: {
                    startFlash()
                }) {
                    Text("SHFW (Custom Firmware) installieren")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }

            Spacer()
        }
        .navigationTitle("Firmware Flashen")
    }

    func startFlash() {
        flashing = true
        statusMessage = "Initialisiere..."

        // Simulierter Flash-Vorgang für die UI-Logik
        // In einer echten App würde hier die BLEService.flashFirmware() Methode aufgerufen
        ble.flashFirmware(data: Data(repeating: 0xAA, count: 10240)) { currentProgress, message in
            DispatchQueue.main.async {
                self.progress = currentProgress
                self.statusMessage = message
                if currentProgress >= 1.0 {
                    self.flashing = false
                }
            }
        }
    }
}
