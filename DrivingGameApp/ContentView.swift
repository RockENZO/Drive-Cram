import SwiftUI
import SceneKit

protocol DrivingDelegate {
    func updateHUD(speed: Double, gear: Int)
}

struct ContentView: View, DrivingDelegate {
    @State private var speed: Double = 0
    @State private var gear: Int = 1

    var body: some View {
        ZStack {
            SceneView(scene: {
                let scene = DrivingScene()
                scene.delegate = self
                return scene
            }(), options: [])
                .ignoresSafeArea()
            VStack {
                Spacer()
                HStack {
                    Text("Gear: \(gear)")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding()
                    Spacer()
                    Text("Speed: \(Int(speed)) km/h")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding()
                }
                .background(Color.black.opacity(0.5))
            }
        }
    }

    func updateHUD(speed: Double, gear: Int) {
        self.speed = speed
        self.gear = gear
    }
}