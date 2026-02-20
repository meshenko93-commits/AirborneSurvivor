//AppDelegate.swift

import UIKit
import Combine
import SwiftUI
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    var orientationLock = UIInterfaceOrientationMask.landscape
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        setupPushSettings()
        setupRoot()
        setupManagers()
        
        return true
    }
    
    private func setupRoot() {
        window = UIWindow()
        
        let viewController: UIViewController
        viewController = O2yvjtPZRRGSC2(rootView: MainView())
        
        window?.rootViewController = viewController
        window?.backgroundColor = .cyan
        window?.makeKeyAndVisible()
    }
}

//MARK: - Push notification
extension AppDelegate: UNUserNotificationCenterDelegate {
    private func setupPushSettings() {
        UNUserNotificationCenter.current().delegate = self
        VlD0MieEU7R9oAnbdMJoMvs.preload()
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        MajAMQqRojZ.shared.schemeReferenceLink = url.absoluteString
        return false
    }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        MajAMQqRojZ.shared.deviceToken = mapDeviceToken(data: deviceToken)
        print("PUSH notifications device Token: \(MajAMQqRojZ.shared.deviceToken)")
    }
    
    private func mapDeviceToken(data: Data) -> String {
        data.reduce("", { $0 + String(format: "%02X", $1) })
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        do {
            let data = try JSONSerialization.data(withJSONObject: userInfo)
            let responseObject: UserInfo = try data.getDecoded()
            
            handleClick(click: responseObject.trackClick)
            
            DispatchQueue.main.async { [weak self] in
                self?.handleNotification(data: responseObject)
            }
        } catch {
            print("error: \(error)")
        }
        completionHandler([.banner, .badge, .sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        do {
            let data = try JSONSerialization.data(withJSONObject: userInfo)
            let responseObject: UserInfo = try data.getDecoded()
            
            handleClick(click: responseObject.trackClick)
            
            DispatchQueue.main.async { [weak self] in
                self?.handleNotification(data: responseObject)
                self?.handleRestartWebView()
            }
        } catch {
            print("error: \(error)")
        }
        completionHandler()
    }
    
    private func handleClick(click url: String?) {
        guard let url = url else { return }
        guard let requestURL = URL(string: url) else {
            print("Invalid URL: \(url)")
            return
        }
        let task = URLSession.shared.dataTask(with: requestURL) { data, response, error in
            if let error = error {
                print("Error during GET request: \(error.localizedDescription)")
                return
            }
            if let httpResponse = response as? HTTPURLResponse {
                print("GET request to \(url) completed with status code: \(httpResponse.statusCode)")
            }
        }
        task.resume()
    }
    
    private func handleNotification(data: UserInfo) {
        VlD0MieEU7R9oAnbdMJoMvs.shared.updateAddParams(param: data.uri ?? "")
    }
    
    private func handleRestartWebView() {
        AppEventPublisher.shared.restartEvent.send()
    }
}

//MARK: - Preload
extension AppDelegate {
    private func setupManagers() {
        StorageService.preload()
        StoreManager.preload()
        SoundsManager.preload()
        MusicManager.preload()
    }
}

//MARK: - AppEventPublisher
final class AppEventPublisher {
    static let shared = AppEventPublisher()
    private init() {}
    
    let restartEvent = PassthroughSubject<Void, Never>()
    let removeLayerEvent = PassthroughSubject<Void, Never>()
}
