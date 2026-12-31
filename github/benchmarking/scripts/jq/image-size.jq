if .layers then [.layers[].size]
| add else error("Image index returned; select a platform manifest") end
| "Compressed layers (bytes)\t\(.)\nCompressed layers (MiB)\t\(. / 1048576)"
