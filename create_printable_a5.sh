#!/bin/bash

usage() {
  {
    echo "Convert an A5 document into printable form on twosided A4"
    echo ""
    echo "Usage: $0 -f file.pdf [-o output.pdf] [-b build_here] [-c]"
    echo "  -f  input file"
    echo "  -o  output file        (default: a5-print-<input file>.pdf)"
    echo "  -b  build directory    (default: ./build)"
  } 1>&2
  exit 1
}

build_folder="./build"

while getopts ":f:o:b:" o; do
  case "${o}" in
  f)
    file_to_print=${OPTARG}
    ;;
  o)
    result_file=${OPTARG}
    ;;
  b)
    build_folder=${OPTARG}
    ;;
  *)
    usage
    ;;
  esac
done
shift $((OPTIND - 1))

if [ -z "${file_to_print}" ]; then
  usage
fi

if [ -z "${result_file}" ]; then
  result_file="a5-print-$file_to_print"
fi

mkdir -p "${build_folder}"

odd="${build_folder}/odd.pdf"
even="${build_folder}/even.pdf"

odd_A="${build_folder}/odd_A.pdf"
odd_B="${build_folder}/odd_B.pdf"
even_A="${build_folder}/even_A.pdf"
even_B="${build_folder}/even_B.pdf"

echo "Generating odd..."
pdftk "$file_to_print" cat 1-endodd output "$odd"

echo "Generating even..."
pdftk "$file_to_print" cat 1-endeven output "$even"

echo "Splitting odd..."
pdftk "$odd" cat 1-endodd output "$odd_A"
pdftk "$odd" cat 1-endeven output "$odd_B"

echo "Splitting even..."
pdftk "$even" cat 1-endodd output "$even_A"
pdftk "$even" cat 1-endeven output "$even_B"

echo "Combining..."
pdftk \
  A="$odd_A" \
  B="$odd_B" \
  C="$even_A" \
  D="$even_B" \
  shuffle A B D C output "$result_file"
