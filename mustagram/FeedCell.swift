//
//  FeedCell.swift
//  mustagram
//
//  Created by mustafa kara on 1.07.2025.
//

import UIKit

class FeedCell: UITableViewCell {
    
    @IBOutlet weak var usernameTF: UILabel!
    @IBOutlet weak var postIV: UIImageView!
    @IBOutlet weak var ppImageView: UIImageView!
    @IBOutlet weak var commentTF: UILabel!
    @IBOutlet weak var likeIV: UIImageView!
    @IBOutlet weak var saveIV: UIImageView!
    @IBOutlet weak var gonderIV: UIImageView!
    @IBOutlet weak var yorumlarIV: UIImageView!
    
    var isLiked = false
    var isSaved = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(toggleLike))
        likeIV.isUserInteractionEnabled = true
        likeIV.addGestureRecognizer(tap)
        
        let tap2 = UITapGestureRecognizer(target: self, action: #selector(toggleSave))
        saveIV.isUserInteractionEnabled = true
        saveIV.addGestureRecognizer(tap2)
        
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleToggleLike))
        doubleTap.numberOfTapsRequired = 2
        postIV.isUserInteractionEnabled = true
        postIV.addGestureRecognizer(doubleTap)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    @objc func toggleLike() {
        isLiked.toggle()
        if isLiked {
            likeIV.image = UIImage(systemName: "heart.fill")
            likeIV.tintColor = .red
        } else {
            likeIV.image = UIImage(systemName: "heart")
            likeIV.tintColor = .black
        }
    }
    
    @objc func toggleSave() {
        isSaved.toggle()
        if isSaved {
            saveIV.image = UIImage(systemName: "bookmark.fill")
            saveIV.tintColor = .black
        } else {
            saveIV.image = UIImage(systemName: "bookmark")
            saveIV.tintColor = .black
        }
    }
    
    @objc func doubleToggleLike() {
        likeIV.image = UIImage(systemName: "heart.fill")
        likeIV.tintColor = .red
    }
}
