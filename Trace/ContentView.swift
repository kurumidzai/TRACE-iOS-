import SwiftUI
import MapKit

struct ContentView: View {
    @EnvironmentObject private var store: PinStore
    @StateObject private var location = LocationManager()
    @State private var camera: MapCameraPosition = .automatic
    @State private var selectedPin: SavedPin?
    @State private var showPins = true
    @State private var toast: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            Map(position: $camera, interactionModes: [.pan, .zoom, .rotate, .pitch]) {
                ForEach(store.pins) { pin in
                    Annotation(pin.title, coordinate: pin.coordinate, anchor: .bottom) {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                                selectedPin = pin
                                camera = .region(MKCoordinateRegion(
                                    center: pin.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
                                ))
                            }
                        } label: {
                            ZStack {
                                Circle().fill(Color(red: 0.43, green: 0.78, blue: 1.0)).frame(width: 38, height: 38)
                                Image(systemName: "mappin.and.ellipse")
                                    .font(.system(size: 17, weight: .bold))
                                    .foregroundStyle(Color.black.opacity(0.82))
                            }
                            .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 2))
                            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
            .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Spacer()
                if let pin = selectedPin {
                    selectedPinCard(pin)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                bottomPanel
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            if let toast {
                Text(toast)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.bottom, 160)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background(Color.black)
        .onChange(of: location.errorMessage) { _, value in
            if let value { showToast(value) }
        }
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(Color.white.opacity(0.13))
                    .frame(width: 44, height: 44)
                Image(systemName: "location.north.circle.fill")
                    .font(.system(size: 23, weight: .semibold))
                    .foregroundStyle(Color.cyan)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("TRACE")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(2.4)
                    .foregroundStyle(.white.opacity(0.65))
                Text("Tes repères, à toi.")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Spacer()
            HStack(spacing: 5) {
                Circle().fill(Color.green).frame(width: 6, height: 6)
                Text("\(store.pins.count) repère\(store.pins.count == 1 ? "" : "s")")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(.ultraThinMaterial, in: Capsule())
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 23, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 23).stroke(.white.opacity(0.10), lineWidth: 1))
    }

    private var bottomPanel: some View {
        VStack(spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("MES ENDROITS")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(.white.opacity(0.48))
                    Text("Garde une trace.")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        if let first = store.pins.first {
                            camera = .region(MKCoordinateRegion(center: first.coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)))
                            selectedPin = first
                        }
                    }
                } label: {
                    Image(systemName: "square.stack.3d.up")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.white.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
            }

            Button {
                location.captureOnce { coordinate in
                    guard let coordinate else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.72)) {
                        store.add(coordinate)
                        selectedPin = store.pins.first
                        camera = .region(MKCoordinateRegion(center: coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)))
                    }
                    showToast("Repère enregistré sur ta carte")
                }
            } label: {
                HStack(spacing: 10) {
                    if location.isRequesting {
                        ProgressView().tint(Color.black)
                    } else {
                        Text("📍").font(.system(size: 19))
                    }
                    Text(location.isRequesting ? "Récupération de la position…" : "Poser un repère ici")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(Color(red: 0.05, green: 0.10, blue: 0.15))
                .padding(.horizontal, 18)
                .frame(height: 58)
                .background(
                    LinearGradient(colors: [Color(red: 0.52, green: 0.88, blue: 1),
                                            Color(red: 0.40, green: 0.72, blue: 1)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 19, style: .continuous)
                )
                .shadow(color: Color.cyan.opacity(0.20), radius: 15, y: 6)
            }
            .buttonStyle(.plain)
            .disabled(location.isRequesting)

            HStack(spacing: 7) {
                Image(systemName: "lock.fill")
                Text("Pas de suivi en direct · Position enregistrée uniquement au clic")
                Spacer(minLength: 0)
            }
            .font(.system(size: 10, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.48))
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 27).stroke(.white.opacity(0.11), lineWidth: 1))
        .padding(.bottom, 8)
    }

    private func selectedPinCard(_ pin: SavedPin) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13).fill(Color.cyan.opacity(0.17)).frame(width: 42, height: 42)
                Image(systemName: "mappin").foregroundStyle(.cyan).font(.system(size: 18, weight: .bold))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(pin.title).font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text(pin.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Button {
                withAnimation { store.delete(pin); selectedPin = nil }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 38, height: 38)
                    .background(.white.opacity(0.09), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 19).stroke(.white.opacity(0.1), lineWidth: 1))
    }

    private func showToast(_ message: String) {
        withAnimation(.spring()) { toast = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeOut) { toast = nil }
        }
    }
}
