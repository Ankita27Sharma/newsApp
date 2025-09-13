//
//  newsTableViewCell.swift
//  newsapp
//
//  Created by  Arvind on 06/09/25.
//

import UIKit

class newsTableViewCell: UITableViewCell {

   @IBOutlet weak var timeLabel: UILabel!
   @IBOutlet weak var categoryLabel: UILabel!
   @IBOutlet weak var authorLabel: UILabel!
  @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var newsImage: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        newsImage.layer.cornerRadius = 20
        newsImage.layer.masksToBounds = true
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
