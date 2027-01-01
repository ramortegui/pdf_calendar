const path = require('node:path');
const { globSync } = require('node:fs');
const CopyWebpackPlugin = require('copy-webpack-plugin');

module.exports = (_env, options) => ({
  devtool: options.mode === 'development' ? 'inline-source-map' : false,
  experiments: { css: true },
  entry: ['./js/app.js', ...globSync('vendor/**/*.js').map(file => `./${file}`)],
  output: {
    filename: 'js/app.js',
    cssFilename: 'css/app.css',
    path: path.resolve(__dirname, '../priv/static')
  },
  stats: {
    colors: !/^win/i.test(process.platform)
  },
  module: {
    rules: [
      {
        test: /\.js$/,
        exclude: /node_modules/,
        use: {
          loader: 'babel-loader'
        }
      }
    ]
  },
  plugins: [
    new CopyWebpackPlugin({ patterns: [{ from: 'static' }] })
  ]
});
