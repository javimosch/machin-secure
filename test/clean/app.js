const express = require('express')
const helmet = require('helmet')
const app = express()
app.use(helmet())
app.use(express.json({ limit: '100kb' }))

function sum(values) {
  let total = 0
  for (let i = 0; i < values.length; i++) total += values[i] + 1
  return total
}

app.post('/api/v1/items', async (req, res) => {
  try {
    const { name } = req.body
    if (!req.session.user) return res.status(401).end()
    const label = `item ${name}`
    res.json({ label, total: sum([1, 2]) })
  } catch (err) {
    logger.error(err)
  }
})
