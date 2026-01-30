//
//  SettingsViewController.swift
//  mustagram
//
//  Created by mustafa kara on 30.06.2025.
//

import UIKit
import Firebase
import FirebaseAuth
class SettingsViewController: UIViewController {

    @IBOutlet weak var usernameLabel: UILabel!
    @IBOutlet weak var ppIV: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()

        ppIV.layer.cornerRadius = ppIV.frame.size.width / 2
        ppIV.clipsToBounds = true
        ppIV.layer.borderWidth = 0.5
        ppIV.layer.borderColor = UIColor.white.cgColor
        ppIV.clipsToBounds = true
        ppIV.image = UIImage(systemName: "person.circle")
        
        
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 240/255, green: 160/255, blue: 180/255, alpha: 1)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]

        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .white

        self.title = "Profile"
        
        let logOutButton = UIBarButtonItem(image: UIImage(systemName: "power"), style: .plain, target: self, action: #selector(logoutClick))
        let backButton = UIBarButtonItem(image: UIImage(systemName: "chevron.backward"), style: .plain, target: self, action: #selector(backClick))
        
        
        navigationItem.rightBarButtonItem = logOutButton
        navigationItem.leftBarButtonItem = backButton
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        fetchUserData()
    }
    
    func fetchUserData() {
            guard let uid = Auth.auth().currentUser?.uid else { return }

            let firestore = Firestore.firestore()
            firestore.collection("Usernames").document(uid).getDocument { (snapshot, error) in
                if let error = error {
                    print("Error fetching user data: \(error.localizedDescription)")
                } else if let document = snapshot, document.exists {
                    let data = document.data()
                    let username = data?["username"] as? String ?? "No username"
                    let ppUrl = data?["ppurl"] as? String ?? ""

                    self.usernameLabel.text = username

                    if !ppUrl.isEmpty, let url = URL(string: ppUrl) {
                        self.ppIV.sd_setImage(with: url, placeholderImage: UIImage(systemName: "person.circle"))
                    } else {
                        self.ppIV.image = UIImage(systemName: "person.circle")
                    }
                }
            }
        }
    
    @IBAction func logoutClick(_ sender: Any) {
        
        do{
            try Auth.auth().signOut()
            self.performSegue(withIdentifier: "toViewController", sender: nil)
        } catch {
            print("Hata!")
        }
    }
    
    @IBAction func backClick(_ sender: Any) {
        self.performSegue(withIdentifier: "toBackVC", sender: nil)
    }
}


