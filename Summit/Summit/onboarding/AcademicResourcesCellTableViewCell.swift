//
//  AcademicResourcesCellTableViewCell.swift
//  Summit
//
//  Created by Akhil Boda on 6/10/2025.
//

import UIKit

class AcademicResourcesCellTableViewCell: UITableViewCell {
    @IBOutlet weak var resourceIconImageView: UIImageView!
    @IBOutlet weak var resourceTitleLabel: UILabel!
    @IBOutlet weak var resourceCaptionLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
