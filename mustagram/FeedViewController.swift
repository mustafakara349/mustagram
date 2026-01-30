//
//  FeedViewController.swift
//  mustagram
//
//  Created by mustafa kara on 30.06.2025.
//

import UIKit
import Firebase
import SDWebImage

class FeedViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    /*
     var emailArray = [String]()
     var commentArray = [String]()
     var imageArray = [String]()
     */
    
    var postArray = [Post]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        tableView.delegate = self
        tableView.dataSource = self
        firebaseGetData()
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 240/255, green: 160/255, blue: 180/255, alpha: 1)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = .white
        self.title = "mustagram"
        
        let dmButton = UIBarButtonItem(image: UIImage(systemName: "paperplane"), style: .plain, target: self, action: #selector(dmIconTapped))
        let camButton = UIBarButtonItem(image: UIImage(systemName: "camera"), style: .plain, target: self, action: #selector(cameraIconTapped))
        
        navigationItem.rightBarButtonItem = dmButton
        navigationItem.leftBarButtonItem = camButton
        
        
        
        //        ppImageView.isUserInteractionEnabled = true
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        navigationController?.hidesBarsOnSwipe = false
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let translation = scrollView.panGestureRecognizer.translation(in: scrollView.superview)
        
        if translation.y < 0 {
            self.navigationController?.setNavigationBarHidden(true, animated: true)
        } else {
            self.navigationController?.setNavigationBarHidden(false, animated: true)
        }
        
        if translation.y < 0 {
            self.tabBarController?.setTabBarHidden(true, animated: true)
        } else {
            self.tabBarController?.setTabBarHidden(false, animated: false)
        }
    }
    
    @objc func cameraIconTapped() {
        performSegue(withIdentifier: "toCamVC", sender: nil)
    }
    
    @objc func dmIconTapped() {
        performSegue(withIdentifier: "toDmVC", sender: nil)
    }
    
    
    
    func firebaseGetData() {
        let firestoreDatabase = Firestore.firestore()
        
        firestoreDatabase.collection("Post").order(by: "tarih", descending: true).addSnapshotListener { (snapshot, error) in
            if let error = error {
                print("Error fetching posts: \(error.localizedDescription)")
            } else {
                guard let snapshot = snapshot, !snapshot.isEmpty else { return }
                self.postArray.removeAll(keepingCapacity: false)
                
                for document in snapshot.documents {
                    if let imageUrl = document.get("gorselurl") as? String,
                       let comment = document.get("yorum") as? String,
                       let email = document.get("email") as? String,
                       let timestamp = document.get("tarih") as? Timestamp {
                        
                        let date = timestamp.dateValue()
                        
                        self.fetchUserInfoFromEmail(email) { (username, ppurl) in
                            let post = Post(email: username ?? email,
                                            comment: comment,
                                            imageUrl: imageUrl,
                                            date: date,
                                            ppUrl: ppurl)
                            
                            self.postArray.append(post)
                            
                            DispatchQueue.main.async {
                                self.postArray.sort(by: { $0.date > $1.date })
                                self.tableView.reloadData()
                            }
                        }
                    }
                }
            }
        }
    }
    
    func fetchUserInfoFromEmail(_ email: String, completion: @escaping (String?, String?) -> Void) {
        let db = Firestore.firestore()
        
        db.collection("Usernames").whereField("email", isEqualTo: email).getDocuments { snapshot, error in
            if let error = error {
                print("Error fetching user info: \(error.localizedDescription)")
                completion(nil, nil)
            } else if let doc = snapshot?.documents.first {
                let username = doc.get("username") as? String
                let ppurl = doc.get("ppurl") as? String
                completion(username, ppurl)
            } else {
                completion(nil, nil)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        //return emailArray.count
        return postArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! FeedCell
        
        let post = postArray[indexPath.row]
        cell.usernameTF.text = postArray[indexPath.row].username
        
        let username = postArray[indexPath.row].username
        let comment = postArray[indexPath.row].comment
        
        cell.postIV.sd_setImage(with: URL(string: self.postArray[indexPath.row].imageUrl))
        
        let boldAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: cell.commentTF.font?.pointSize ?? 14)]
        let regularAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: cell.commentTF.font?.pointSize ?? 14)]
        
        let attributedText = NSMutableAttributedString(string: username, attributes: boldAttrs)
        attributedText.append(NSAttributedString(string: " \(comment)", attributes: regularAttrs))
        cell.commentTF.attributedText = attributedText
        
        if let urlString = post.ppUrl, let url = URL(string: urlString) {
            cell.ppImageView.sd_setImage(with: url, placeholderImage: UIImage(systemName: "person.crop.circle"))
        } else {
            cell.ppImageView.image = UIImage(systemName: "person.crop.circle")
        }
        
        // Görseli yuvarlak yap ve içeriği doldur
        cell.ppImageView.layer.cornerRadius = cell.ppImageView.frame.width / 2
        cell.ppImageView.clipsToBounds = true
        cell.ppImageView.contentMode = .scaleAspectFill
        
        //cell.usernameTF.text = emailArray[indexPath.row]
        //cell.commentTF.text = commentArray[indexPath.row]
        //cell.postIV.sd_setImage(with: URL(string: self.imageArray[indexPath.row]))
        
        cell.ppImageView.isUserInteractionEnabled = true
        cell.ppImageView.tag = indexPath.row
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(ppIVTapped))
        cell.ppImageView.addGestureRecognizer(tapGesture)
        
        cell.usernameTF.isUserInteractionEnabled = true
        cell.usernameTF.tag = indexPath.row
        let tapGesture2 = UITapGestureRecognizer(target: self, action: #selector(ppIVTapped))
        cell.usernameTF.addGestureRecognizer(tapGesture2)
        
        cell.yorumlarIV.isUserInteractionEnabled = true
        let tapGesture3 = UITapGestureRecognizer(target: self, action: #selector(yorumlarTapped))
        cell.yorumlarIV.addGestureRecognizer(tapGesture3)
        
        cell.saveIV.isUserInteractionEnabled = true
        let tapGesture4 = UITapGestureRecognizer(target: self, action: #selector(kaydetTapped))
        cell.saveIV.addGestureRecognizer(tapGesture4)
        
        cell.gonderIV.isUserInteractionEnabled = true
        let tapGesture5 = UITapGestureRecognizer(target: self, action: #selector(gonderTapped))
        cell.gonderIV.addGestureRecognizer(tapGesture5)
        
        
        return cell
    }
    
   
    
    @objc func ppIVTapped(_ sender: UITapGestureRecognizer) {
        if let tappedIndex = sender.view?.tag {
            let post = postArray[tappedIndex]
            performSegue(withIdentifier: "toUserPageVC", sender: post)
        }
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "toUserPageVC" {
            if let userVC = segue.destination as? UserPageViewController,
               let post = sender as? Post {
                userVC.selectedUser = post.username
                userVC.selectedPPUrl = post.ppUrl
            }
        }
    }
    
    @objc func yorumlarTapped() {
        performSegue(withIdentifier: "toYorumVC", sender: nil)
    }
    @objc func kaydetTapped() {
        performSegue(withIdentifier: "toKaydetVC", sender: nil)
    }
    @objc func gonderTapped() {
        performSegue(withIdentifier: "toGonderVC", sender: nil)
    }
}
