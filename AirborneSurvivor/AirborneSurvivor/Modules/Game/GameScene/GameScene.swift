//GameScene.swift

import SpriteKit
import GameplayKit
import SwiftUI
import Combine

//MARK: - GameScene
class GameScene: SKScene {
    var viewModel: GameSceneModel!
    
    // MARK: - Sprite Node
    private var blockLifeNode: SKNode?
    private var backgroundNode: SKSpriteNode?
    private var infoNode: SKSpriteNode?
    private var gameCamera: SKCameraNode?

    // MARK: - Buttons
    private var radarButton: ButtonNode?
    private var nitroButton: ButtonNode?
    private var shieldButton: ButtonNode?
    
    // MARK: - Labels
    private var radarLabel: SKLabelNode?
    private var nitroLabel: SKLabelNode?
    private var shieldLabel: SKLabelNode?
    private var scoreLabel: SKLabelNode?
    
    // MARK: - Custom Nodes
    private var plane: PlaneNode!
    
    // MARK: - Halpers
    private var joystick: JoystickController?
    private var backgroundManager: ParallaxBackgroundManager?
    private var rocketsManager: RocketsManager?
    private var cloudsManager: CloudsManager?
    private var antiRadarManager: AntiRadarManager?
    
    // MARK: - Resources
    private let explosionAtlas = SKTextureAtlas(named: "explosion_atlas")
    
    private var cancellables: Set<AnyCancellable> = .init()
    
    override func didMove(to view: SKView) {
        configure(view)
        setPhysicsSettings()
        setupGameSubviews()
        setupSubscriptions()
        checkTutorialEnable()
    }
    
    private func configure(_ view: SKView) {
        backgroundColor = .clear
    }
    
    private func setPhysicsSettings() {
        physicsWorld.contactDelegate = self
    }
    
    private func setupSubscriptions() {
        cancellables.insert(viewModel.$lifesCount.sink { [weak self] value in
            self?.updateLifesCount(value)
        })
        cancellables.insert(viewModel.$scoreCount.sink { [weak self] value in
            self?.updateScoreCount(value)
        })
        cancellables.insert(viewModel.$nitroCount.sink { [weak self] value in
            self?.updateBoostCount(.nitro, value)
        })
        cancellables.insert(viewModel.$shieldCount.sink { [weak self] value in
            self?.updateBoostCount(.shield, value)
        })
        cancellables.insert(viewModel.$radarCount.sink { [weak self] value in
            self?.updateBoostCount(.radar, value)
        })
    }
}

extension GameScene {
    func startGame() {
        viewModel.startScoreTimer()
        setPause(false)
    }
    
    func checkTutorialEnable() {
        setPause(viewModel.storage.tutorialIsActive)
    }
}

//MARK: - Setup Subviews
extension GameScene {
    private func setupGameSubviews() {
        setupNodes()
        setupButtons()
        setupLabels()
        setupBackground()
        setupJoystick()
        setupPlane()
        setupRocket()
        setupClouds()
        setupRadar()
    }
    
    private func setupNodes() {
        blockLifeNode = self.childNode(withName: "//blockLifeNode")
        
        backgroundNode = self.childNode(withName: "//backgroundNode") as? SKSpriteNode
        
        infoNode = self.childNode(withName: "//infoNode") as? SKSpriteNode
        
        gameCamera = self.childNode(withName: "//gameCamera") as? SKCameraNode
        self.camera = gameCamera
    }
    
    private func setupButtons() {
        radarButton = self.childNode(withName: "//radarButton") as? ButtonNode
        radarButton?.action = { [weak self] in self?.radarButtonAction() }
        
        nitroButton = self.childNode(withName: "//nitroButton") as? ButtonNode
        nitroButton?.action = { [weak self] in self?.nitroButtonAction() }
        
        shieldButton = self.childNode(withName: "//shieldButton") as? ButtonNode
        shieldButton?.action = { [weak self] in self?.shieldButtonAction() }
    }
    
    private func setupLabels() {
        radarLabel = self.childNode(withName: "//radarLabel") as? SKLabelNode
        
        nitroLabel = self.childNode(withName: "//nitroLabel") as? SKLabelNode
        
        shieldLabel = self.childNode(withName: "//shieldLabel") as? SKLabelNode
        
        scoreLabel = self.childNode(withName: "//scoreLabel") as? SKLabelNode
        
        applyFontForLabels(to: self)
    }
    
    private func setupBackground() {
        guard let backgroundNode else { return }
        backgroundNode.removeFromParent()
        gameCamera?.addChild(backgroundNode)
        backgroundManager = ParallaxBackgroundManager(sprite: backgroundNode)
    }
    
    private func setupJoystick() {
        guard let gameCamera else { return }
        joystick = JoystickController(scene: self, camera: gameCamera)
        joystick?.applySizes(baseRadius: 60, knobRadius: 30)
    }
    
    private func setupPlane() {
        let plane = PlaneNode(type: viewModel.planeType)
        self.plane = plane
        addChild(plane)
        
        plane.startTrail()
    }
    
    private func setupRocket() {
        rocketsManager = RocketsManager(
            scene: self,
            targetPlane: plane,
            viewportSize: size
        )
        rocketsManager?.start()
    }
    
    private func setupClouds() {
        let clouds = CloudsManager(
            scene: self,
            camera: camera,
            viewportSize: size
        )
        clouds.debugLog = false
        clouds.start(initialDelay: 0.5)
        
        cloudsManager = clouds
    }
    
    private func setupRadar() {
        guard let gameCamera else { return }
        let r = max(plane.size.width, plane.size.height) * 0.85
        antiRadarManager = AntiRadarManager(camera: gameCamera, radius: r)
    }
}

//MARK: - Buttons action
extension GameScene {
    private func nitroButtonAction() {
        play(.nitro)
        viewModel.useNitro()
        activateBoostInfo(.nitro)
        plane?.activateNitro(onDepleted: { [weak self] in
            self?.viewModel.nitroIsActive = false
            self?.updateBoostCount(.nitro)
        })
    }
    
    private func shieldButtonAction() {
        play(.shield)
        viewModel.useShield()
        activateBoostInfo(.shield)
        plane?.activateShield(hits: GameConstants.Stats.shieldBoostDamage)
    }
    
    private func radarButtonAction() {
        play(.radar)
        viewModel.useRadar()
        activateBoostInfo(.radar)
        antiRadarManager?.start()
    }
}

// MARK: - Touches
extension GameScene {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        joystick?.touchesBegan(touches)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        joystick?.touchesMoved(touches)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        joystick?.touchesEnded(touches)
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        joystick?.cancel()
    }
}

// MARK: - Physics Contact Delegate
extension GameScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        if let (plane, rocket) = contact.nodes(matching: PC.plane, PC.rocket) {
            handleRocketToPlane(plane, rocket)
        }
        if let (rocket1, rocket2) = contact.nodes(matching: PC.rocket, PC.rocket) {
            handleRocketToRocket(rocket1, rocket2)
        }
        if let (drone, rocket) = contact.nodes(matching: PC.drone, PC.rocket) {
            handleDroneToRocket(drone, rocket)
        }
    }
}

//MARK: - Contact handles methods
extension GameScene {
    private func handleRocketToPlane(_ plane: SKNode, _ rocket: SKNode) {
        guard let rocketNode = rocket as? RocketNode else { return }
        guard let planeNode = plane as? PlaneNode else { return }
        play(.explosion)
        
        if viewModel.shieldIsActive {
            rocketsManager?.destroy(rocketNode, explosionAtlas)
            planeNode.consumeShieldHit(onDepleted: { [weak self] in
                self?.viewModel.shieldIsActive = false
                self?.updateBoostCount(.shield)
            })
        } else {
            rocketsManager?.destroyAll(explosionAtlas)
            viewModel.decreaseLifesCount()
            
            if viewModel.lifesCount > 0 {
                planeNode.startRecovery()
            } else {
                planeNode.destroy(explosionAtlas)
                gameOver()
            }
        }
    }
    
    private func handleRocketToRocket(_ rocket1: SKNode, _ rocket2: SKNode) {
        guard let rocket1Node = rocket1 as? RocketNode else { return }
        guard let rocket2Node = rocket2 as? RocketNode else { return }
        
        rocketsManager?.destroy(rocket1Node, explosionAtlas)
        rocketsManager?.destroy(rocket2Node, explosionAtlas)
        viewModel.addScoreForDestroyedRocket()
        animateScoreBump()
        play(.explosion)
    }
    
    private func handleDroneToRocket(_ drone: SKNode, _ rocket: SKNode) {
        guard let rocketNode = rocket as? RocketNode else { return }
        guard let droneNode = drone as? SKSpriteNode else { return }
        
        rocketsManager?.destroy(rocketNode, explosionAtlas)
        play(.explosion)
        
        if let antiRadarManager, antiRadarManager.handleDroneCollision(droneNode) {
            viewModel.radarIsActive = false
            updateBoostCount(.radar)
        }
    }
}

//MARK: - Update methods
extension GameScene {
    override func didSimulatePhysics() {
        super.didSimulatePhysics()
        guard let plane, plane.isFlying else { return }
        
        let dt = GameConstants.Stats.dt
        let input: CGVector = joystick?.vector ?? .zero
        let velocity = plane.velocity
        
        updatePlaneMovement(input: input, dt: dt)
        backgroundManager?.update(withDirection: velocity, dt: dt)
        rocketsManager?.update(dt: dt)
        cloudsManager?.update(planeDirection: velocity)
        gameCamera?.position = plane.position
    }
}

//MARK: - Calculacions and other methods
extension GameScene {
    private func play(_ name: SoundName) {
        SoundsManager.shared.playSound(name)
    }
    
    private func applyFontForLabels(to node: SKNode) {
        if let label = node as? SKLabelNode {
            label.fontName = GameConstants.Resources.fontName
        }
        node.children.forEach { applyFontForLabels(to: $0) }
    }
    
    private func updatePlaneMovement(input: CGVector, dt: CGFloat) {
        plane.update(with: input, dt: dt)
    }
    
    private func updateLifesCount(_ value: Int) {
        let life = blockLifeNode?.childNode(withName: "life\(value + 1)Node")
        guard let lifeNode = life as? SKSpriteNode else { return }
        lifeDecreasedAnimation(lifeNode)
    }
    
    private func updateScoreCount(_ value: Int) {
        scoreLabel?.text = value.formattedString
    }
    
    private func updateBoostCount(_ boost: BoostType, _ count: Int? = nil) {
        switch boost {
            case .shield:
                applyBoostUI(
                    label: shieldLabel,
                    isOn: viewModel.shieldIsActive,
                    button: shieldButton,
                    count: count ?? viewModel.shieldCount,
                    max: boost.maxCount
                )
            case .nitro:
                applyBoostUI(
                    label: nitroLabel,
                    isOn: viewModel.nitroIsActive,
                    button: nitroButton,
                    count: count ?? viewModel.nitroCount,
                    max: boost.maxCount
                )
            case .radar:
                applyBoostUI(
                    label: radarLabel,
                    isOn: viewModel.radarIsActive,
                    button: radarButton,
                    count: count ?? viewModel.radarCount,
                    max: boost.maxCount
                )
        }
    }
    
    private func applyBoostUI(label: SKLabelNode?, isOn: Bool, button: SKNode?, count: Int, max: Int) {
        label?.text = "\(count)/\(max)"
        
        let enabled = count > 0 && !isOn
        button?.isUserInteractionEnabled = enabled
        button?.alpha = enabled ? 1 : 0.7
    }
    
    private func gameOver() {
        viewModel.stopScoreTimer()
        
        joystick?.cancel()
        joystick = nil
        
        rocketsManager?.destroyAll(explosionAtlas)
        rocketsManager?.stop()
        
        cloudsManager?.stop()
        
        antiRadarManager?.stop(animated: true)
        
        run(SKAction.wait(forDuration: 1)) { [weak self] in
            self?.viewModel.openGameOverPopup()
        }
    }
}

//MARK: - Boost methods
extension GameScene {
    private func activateBoostInfo(_ boost: BoostType) {
        infoNode?.removeAllActions()
        
        let texture = SKTexture(imageNamed: boost.infoImage)
        let setNewImage = SKAction.setTexture(texture)
        let fadeOut = SKAction.fadeOut(withDuration: 0)
        let fadeIn = SKAction.fadeIn(withDuration: 0.5)
        let wait = SKAction.wait(forDuration: 2.5)
        let fadeOutSecond = SKAction.fadeOut(withDuration: 1)
        let sequence = SKAction.sequence([
            fadeOut,
            setNewImage,
            fadeIn,
            wait,
            fadeOutSecond
        ])
        infoNode?.run(sequence)
    }
}

// MARK: - Animations
extension GameScene {
    private func lifeDecreasedAnimation(_ lifeNode: SKSpriteNode) {
        let changeName = SKAction.run { lifeNode.name = "lifeIsGone" }
        let scaleUp    = SKAction.scale(to: 1.3, duration: 0.1)
        let shrink     = SKAction.scale(to: 0.0, duration: 0.5)
        let fadeOut    = SKAction.fadeOut(withDuration: 0.5)
        let group      = SKAction.group([shrink, fadeOut])
        let remove     = SKAction.removeFromParent()
        let sequence   = SKAction.sequence([changeName, scaleUp, group, remove])
        
        if let parent = lifeNode.parent {
            let label = SKLabelNode(text: "-1")
            label.fontName = GameConstants.Resources.fontName
            label.fontSize = 38
            label.fontColor = .white
            label.zPosition = lifeNode.zPosition + 1
            label.position = lifeNode.position
            label.setScale(0.7)
            parent.addChild(label)
            
            let moveUp = SKAction.moveBy(x: 0, y: 5, duration: 2)
            moveUp.timingMode = .easeOut
            let wait   = SKAction.wait(forDuration: 0.5)
            let fade   = SKAction.fadeOut(withDuration: 1.5)
            let fadeSec = SKAction.sequence([wait, fade])
            let group  = SKAction.group([moveUp, fadeSec])
            let remove = SKAction.removeFromParent()
            label.run(.sequence([group, remove]))
        }
        lifeNode.run(sequence)
    }
    
    private func animateScoreBump() {
        guard let label = scoreLabel else { return }
        let highlightColor = SKColor.customPink
        let originalColor = label.fontColor ?? .white
        label.fontColor = originalColor
        
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.15)
        scaleUp.timingMode = .easeOut
        
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.35)
        scaleDown.timingMode = .easeIn
        
        let colorToYellow = SKAction.customAction(withDuration: 0.15) { node, t in
            guard let label = node as? SKLabelNode else { return }
            label.fontColor = originalColor.interpolate(to: highlightColor, progress: t / 0.15)
        }
        let colorBack = SKAction.customAction(withDuration: 0.35) { node, t in
            guard let label = node as? SKLabelNode else { return }
            label.fontColor = highlightColor.interpolate(to: originalColor, progress: t / 0.35)
        }
        let groupUp = SKAction.group([scaleUp, colorToYellow])
        let groupDown = SKAction.group([scaleDown, colorBack])
        let sequence = SKAction.sequence([groupUp, groupDown])
        
        label.run(sequence, withKey: "score.bump")
    }
}

//MARK: - Pause
extension GameScene {
    func setPause(_ pause: Bool) {
        isPaused = pause
    }
}

struct GameView14r241_Previews: PreviewProvider {
    static var previews: some View {
        GameView(viewModel: .init(headerViewModel: .init()))
    }
}
