//
//  kullanicilarCell.swift
//  mustagram
//
//  Created by Mustafa KARA on 21.08.2025.
//

import UIKit
import SDWebImage

class KullanicilarCell: UITableViewCell {
    @IBOutlet weak var sharePPIV: UIImageView!
    @IBOutlet weak var shareUsernameLabel: UILabel!
    
    override func awakeFromNib() {
            super.awakeFromNib()
            sharePPIV.layer.cornerRadius = sharePPIV.frame.height / 2
            sharePPIV.clipsToBounds = true
        }
        
        func configure(with user: User) {
            shareUsernameLabel.text = user.username
            if let url = URL(string: user.profileUrl) {
                sharePPIV.sd_setImage(with: url, completed: nil)
            }
        }

}
