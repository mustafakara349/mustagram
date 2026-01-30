//
//  GonderiPaylasViewController.swift
//  mustagram
//
//  Created by Mustafa KARA on 21.08.2025.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

struct User {
    let uid: String
    let username: String
    let profileUrl: String
}

class GonderiPaylasViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var kullanicilarTableView: UITableView!
        
    var users = [User]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        kullanicilarTableView.delegate = self
        kullanicilarTableView.dataSource = self
        kullanicilarTableView.tableFooterView = UIView()
        
        fetchUsers()

    }
    
    func fetchUsers() {
            let db = Firestore.firestore()
            db.collection("Usernames").getDocuments { snapshot, error in
                if let error = error {
                    print(error.localizedDescription)
                    return
                }
                self.users = snapshot?.documents.compactMap({ doc in
                    let data = doc.data()
                    return User(
                        uid: doc.documentID,
                        username: data["username"] as? String ?? "",
                        profileUrl: data["ppurl"] as? String ?? ""
                    )
                }) ?? []
                print("Fetched users: \(self.users.count)")

                self.kullanicilarTableView.reloadData()
            }
        }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "KullanicilarCell", for: indexPath) as! KullanicilarCell
        cell.configure(with: users[indexPath.row])
        return cell
    }
    

    

}
