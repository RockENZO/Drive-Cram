import SceneKit
import GameController

class DrivingScene: SCNScene, SCNSceneRendererDelegate {
    var car: SCNNode!
    var cameraNode: SCNNode!
    var currentGear = 1
    var controller: GCController?
    var speed: CGFloat = 0
    var direction: CGFloat = 0
    var throttle: Float = 0
    var brakeValue: Float = 0
    let gearSpeeds: [CGFloat] = [0, 30, 60, 90, 120, 150]
    var traffic: [SCNNode] = []
    var goal: SCNNode!
    var delegate: DrivingDelegate?

    override init() {
        super.init()
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setup() {
        // Camera
        let camera = SCNCamera()
        cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 10, 20)
        rootNode.addChildNode(cameraNode)

        // Light
        let light = SCNLight()
        light.type = .omni
        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(0, 10, 10)
        rootNode.addChildNode(lightNode)

        // Ambient light
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white.withAlphaComponent(0.3)
        let ambientNode = SCNNode()
        ambientNode.light = ambientLight
        rootNode.addChildNode(ambientNode)

        // Car
        car = SCNNode(geometry: SCNBox(width: 2, height: 1, length: 4, chamferRadius: 0.1))
        car.geometry?.firstMaterial?.diffuse.contents = UIColor.red
        car.position = SCNVector3(0, 0.5, 0)
        car.physicsBody = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: car.geometry!, options: nil))
        car.physicsBody?.mass = 1000
        rootNode.addChildNode(car)

        // Road
        let road = SCNNode(geometry: SCNPlane(width: 20, height: 2000))
        road.geometry?.firstMaterial?.diffuse.contents = UIColor.black
        road.eulerAngles = SCNVector3(-Float.pi/2, 0, 0)
        road.position = SCNVector3(0, 0, 0)
        road.physicsBody = SCNPhysicsBody(type: .static, shape: SCNPhysicsShape(geometry: road.geometry!, options: nil))
        rootNode.addChildNode(road)

        // Road lines
        for i in 0..<40 {
            let line = SCNNode(geometry: SCNBox(width: 0.2, height: 0.01, length: 10, chamferRadius: 0))
            line.geometry?.firstMaterial?.diffuse.contents = UIColor.white
            line.position = SCNVector3(0, 0.01, Float(i * 50) - 1000)
            rootNode.addChildNode(line)
        }

        // Buildings
        for _ in 0..<20 {
            let building = SCNNode(geometry: SCNBox(width: 5, height: Float.random(in: 10...30), length: 5, chamferRadius: 0))
            building.geometry?.firstMaterial?.diffuse.contents = UIColor.gray
            building.position = SCNVector3(Float.random(in: -50...50), building.geometry!.boundingBox.max.y, Float.random(in: -1000...1000))
            rootNode.addChildNode(building)
        }

        // Traffic
        for _ in 0..<10 {
            spawnTraffic()
        }

        // Pedestrians
        for _ in 0..<5 {
            spawnPedestrian()
        }

        // Goal
        goal = SCNNode(geometry: SCNSphere(radius: 2))
        goal.geometry?.firstMaterial?.diffuse.contents = UIColor.green
        goal.position = SCNVector3(0, 1, -500)
        rootNode.addChildNode(goal)

        // Controller setup
        NotificationCenter.default.addObserver(self, selector: #selector(controllerConnected), name: .GCControllerDidConnect, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(controllerDisconnected), name: .GCControllerDidDisconnect, object: nil)
        GCController.startWirelessControllerDiscovery()

        if let controller = GCController.controllers().first {
            self.controller = controller
            setupController()
        }
    }

    @objc func controllerConnected(notification: Notification) {
        if let controller = notification.object as? GCController {
            self.controller = controller
            setupController()
        }
    }

    @objc func controllerDisconnected(notification: Notification) {
        self.controller = nil
    }

    func setupController() {
        guard let controller = controller else { return }
        controller.extendedGamepad?.rightThumbstick.valueChangedHandler = { (thumbstick, xValue, yValue) in
            if yValue > 0.5 {
                self.shiftUp()
            } else if yValue < -0.5 {
                self.shiftDown()
            }
        }
        controller.extendedGamepad?.leftTrigger.valueChangedHandler = { (button, value, pressed) in
            self.throttle = value
        }
        controller.extendedGamepad?.rightTrigger.valueChangedHandler = { (button, value, pressed) in
            self.brakeValue = value
        }
        controller.extendedGamepad?.leftThumbstick.valueChangedHandler = { (thumbstick, xValue, yValue) in
            self.steer(xValue: xValue)
        }
        controller.extendedGamepad?.buttonA.valueChangedHandler = { (button, value, pressed) in
            if pressed {
                self.resetGame()
            }
        }
    }

    func shiftUp() {
        if currentGear < 5 {
            currentGear += 1
        }
    }

    func shiftDown() {
        if currentGear > 1 {
            currentGear -= 1
        }
    }

    func steer(xValue: Float) {
        direction = CGFloat(xValue) * 0.05
    }

    func spawnTraffic() {
        let trafficCar = SCNNode(geometry: SCNBox(width: 2, height: 1, length: 4, chamferRadius: 0.1))
        trafficCar.geometry?.firstMaterial?.diffuse.contents = UIColor.blue
        trafficCar.position = SCNVector3(Float.random(in: -8...8), 0.5, Float.random(in: -500...500))
        trafficCar.physicsBody = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: trafficCar.geometry!, options: nil))
        trafficCar.physicsBody?.velocity = SCNVector3(0, 0, 50)
        rootNode.addChildNode(trafficCar)
        traffic.append(trafficCar)
    }

    func spawnPedestrian() {
        let pedestrian = SCNNode(geometry: SCNCylinder(radius: 0.5, height: 2))
        pedestrian.geometry?.firstMaterial?.diffuse.contents = UIColor.yellow
        pedestrian.position = SCNVector3(Float.random(in: -10...10), 1, Float.random(in: -500...500))
        pedestrian.physicsBody = SCNPhysicsBody(type: .dynamic, shape: SCNPhysicsShape(geometry: pedestrian.geometry!, options: nil))
        rootNode.addChildNode(pedestrian)
        traffic.append(pedestrian) // treat as traffic
    }

    func resetGame() {
        car.position = SCNVector3(0, 0.5, 0)
        car.eulerAngles = SCNVector3(0, 0, 0)
        car.physicsBody?.velocity = SCNVector3(0, 0, 0)
        car.physicsBody?.angularVelocity = SCNVector4(0, 0, 0, 0)
        speed = 0
        currentGear = 1
        throttle = 0
        brakeValue = 0
        direction = 0
    }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        // Update speed
        let maxSpeed = gearSpeeds[currentGear]
        speed = maxSpeed * CGFloat(throttle) * (1 - brakeValue * 0.8)

        // Apply force
        let force = SCNVector3(sin(car.eulerAngles.y) * Float(speed), 0, cos(car.eulerAngles.y) * Float(speed))
        car.physicsBody?.applyForce(force, asImpulse: false)

        // Steering
        car.physicsBody?.applyTorque(SCNVector4(0, 1, 0, Float(direction) * 100), asImpulse: false)

        // Camera follow
        cameraNode.position = SCNVector3(car.position.x, car.position.y + 10, car.position.z + 20)
        cameraNode.look(at: car.position)

        // Traffic
        for t in traffic {
            t.position.z += 0.5
            if t.position.z > car.position.z + 200 {
                t.position.z = car.position.z - 200
                t.position.x = Float.random(in: -8...8)
                t.physicsBody?.velocity = SCNVector3(0, 0, 50)
            }
        }

        // Check goal
        if distance(car.position, goal.position) < 5 {
            // Win - perhaps show message
            print("You reached the goal!")
        }

        // Update HUD
        delegate?.updateHUD(speed: Double(speed * 3.6), gear: currentGear)
    }

    func distance(_ a: SCNVector3, _ b: SCNVector3) -> Float {
        let dx = a.x - b.x
        let dy = a.y - b.y
        let dz = a.z - b.z
        return sqrt(dx*dx + dy*dy + dz*dz)
    }
}