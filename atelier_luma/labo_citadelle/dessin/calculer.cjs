const {cuire} = require('../../commun/pinceaux.cjs')
cuire(require('node:path').resolve(__dirname,'../calques'),{
  sol: [[12,252,1648,472], require('./sol.cjs')],
  ouest: [[404,310,292,236], require("./terrasses.cjs").ouest],
  centre: [[672,260,324,338], require("./terrasses.cjs").centre],
  est: [[961,299,618,326], require("./terrasses.cjs").est],
  piste: [[200,269,1266,354], require("./piste.cjs")],
  accents: [[204,284,842,451], require("./details.cjs").accents],
  ...require('../../commun/details.cjs').calques,
})
