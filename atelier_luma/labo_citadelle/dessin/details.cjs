const {ovale,lumiere} = require('../../commun/pinceaux.cjs')
const {feuilles,galet} = require('../../commun/details.cjs')

function accents() {
  feuilles(468,471,.6)
  feuilles(595,482,.814)
  galet(532,583,1,.05)
  galet(562,592,.49,.11)
  galet(1002,629,.768,-.19)
  galet(987,635,.154,.08)
  galet(244,318,.73,-.08)
  galet(226,326,.32,-.13)
  ovale(589,598,1.94,.98,'d481b4',.51)
  ovale(275,308,1.84,.74,'eb827e',.69)
  lumiere(835,423,85,21,'fe3829',.64)
  lumiere(822,418,70,37,'fb6a27',.37)
}
module.exports={accents}
