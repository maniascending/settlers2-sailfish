# Minimal build of opusfile (no HTTP streaming) for the Sailfish cross build.
project('opusfile', 'c', version: '0.12')
ogg_dep = dependency('ogg', fallback: ['ogg', 'libogg_dep'])
opus_dep = dependency('opus', fallback: ['opus', 'opus_dep'])
inc = include_directories('include')
lib = static_library('opusfile',
  'src/info.c', 'src/internal.c', 'src/opusfile.c', 'src/stream.c',
  include_directories: inc,
  c_args: ['-DOP_DISABLE_HTTP'],
  dependencies: [ogg_dep, opus_dep])
opusfile_dep = declare_dependency(link_with: lib, include_directories: inc,
  dependencies: [ogg_dep, opus_dep])
