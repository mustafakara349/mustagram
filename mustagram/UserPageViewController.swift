//
//  UserPageViewController.swift
//  mustagram
//
//  Created by Mustafa KARA on 20.08.2025.
//

import UIKit
import FirebaseFirestore
import SDWebImage

class UserPageViewController: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource {
    
    @IBOutlet weak var ppUP: UIImageView!
    @IBOutlet weak var labelUP: UILabel!
    @IBOutlet weak var postSayisiLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    
    var selectedUser: String?
    var selectedPPUrl: String?
    private var posts: [String] = []

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupPP()
        setupNavigationBar()
        setupCollectionViewLayout()
        
        if let username = selectedUser {
            labelUP.text = username
            fetchPosts(for: username)
            fetchPostCount(for: username)

        }
        
        if let ppUrl = selectedPPUrl, let url = URL(string: ppUrl) {
            ppUP.sd_setImage(with: url, completed: nil)
        }
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return posts.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PostCell", for: indexPath) as! PostCell
                let imageUrl = posts[indexPath.item]
                if let url = URL(string: imageUrl) {
                    cell.postImageView.sd_setImage(with: url, placeholderImage: UIImage(systemName: "photo"))
                } else {
                    cell.postImageView.image = UIImage(systemName: "photo")
                }
                cell.postImageView.contentMode = .scaleAspectFill
                cell.postImageView.clipsToBounds = true
                return cell
    }
    
    
    func fetchPostCount(for username: String) {
        let db = Firestore.firestore()
        db.collection("Usernames").whereField("username", isEqualTo: username).getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching user info: \(error.localizedDescription)")
                return
            }
            if let doc = snapshot?.documents.first,
               let email = doc.get("email") as? String {
                db.collection("Post").whereField("email", isEqualTo: email).getDocuments { snapshot, error in
                    if let error = error {
                        print("Error fetching post count: \(error.localizedDescription)")
                        return
                    }
                    if let snapshot = snapshot {
                        let count = snapshot.documents.count
                        DispatchQueue.main.async {
                            self.postSayisiLabel.text = "\(count)"
                        }
                    }
                }
            }
        }
    }
    
    private func fetchPosts(for username: String) {
           let db = Firestore.firestore()

           db.collection("Usernames").whereField("username", isEqualTo: username).getDocuments { snapshot, error in
               if let error = error {
                   print("Error fetching user info: \(error.localizedDescription)")
                   return
               }
               guard let doc = snapshot?.documents.first,
                     let email = doc.get("email") as? String else {
                   return
               }

               db.collection("Post").whereField("email", isEqualTo: email).order(by: "tarih", descending: true)
               db.collection("Post").whereField("email", isEqualTo: email).getDocuments { snapshot, error in
                   if let error = error {
                       print("Error fetching posts: \(error.localizedDescription)")
                       return
                   }

                   let urls = snapshot?.documents.compactMap { $0.get("gorselurl") as? String } ?? []

                   DispatchQueue.main.async {
                       self.posts = urls
                       self.collectionView.reloadData()
                       self.postSayisiLabel.text = "\(urls.count)"
                       print("Postlar:", urls)
                   }
               }
           }
       }
    
    private func setupCollectionViewLayout() {
            if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                let spacing: CGFloat = 2
                let totalSpacing = spacing * 2
                let side = floor((view.bounds.width - totalSpacing) / 3)
                layout.itemSize = CGSize(width: side, height: side)
                layout.minimumLineSpacing = spacing
                layout.minimumInteritemSpacing = spacing
                collectionView.contentInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)
                collectionView.backgroundColor = .clear
            }
        }
    
    private func setupPP() {
        ppUP.layer.cornerRadius = ppUP.frame.size.width / 2
        ppUP.clipsToBounds = true
        ppUP.layer.borderWidth = 0.5
        ppUP.layer.borderColor = UIColor.white.cgColor
        ppUP.image = UIImage(systemName: "person.circle")
    }
    
    private func setupNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 240/255, green: 160/255, blue: 180/255, alpha: 1)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
    }
    
    @IBAction func backbuttontapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func followButton(_ sender: Any) {
    }
    
    @IBAction func messageButton(_ sender: Any) {
        
    }
}
