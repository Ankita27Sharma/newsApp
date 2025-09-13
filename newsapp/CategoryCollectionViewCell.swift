//
//  CategoryCollectionViewCell.swift
//  newsapp
//
//  Created by  Arvind on 06/09/25.
//

import UIKit

class CategoryCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var categoryView: UIView!
    
    @IBOutlet weak var categoryTitleLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        categoryView.layer.cornerRadius = 20
        categoryView.layer.borderWidth = 1
        
        categoryView.layoutMargins = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
    }
    func configure(with category: Category) {
        categoryTitleLabel.text = category.name
        categoryView.backgroundColor = category.isSelected ? .appCustomOrange : UIColor.white
        categoryView.layer.borderColor = category.isSelected ? UIColor.appCustomOrange.cgColor : UIColor.gray.cgColor
               categoryTitleLabel.textColor = category.isSelected ? UIColor.white : UIColor.gray
    }
}
