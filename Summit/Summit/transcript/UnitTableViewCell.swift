//
//  UnitTableViewCell.swift
//  Summit
//
//  Created by Akhil Boda on 31/10/2025.
//

import UIKit

class UnitTableViewCell: UITableViewCell {
    //outlets
    @IBOutlet weak var unitCodeLabel: UILabel!
    @IBOutlet weak var unitNameLabel: UILabel!
    @IBOutlet weak var gradeLabel: UILabel!
    @IBOutlet weak var creditPointsLabel: UILabel!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
