#!/bin/bash

# Define ANSI color codes for 256-color Orange output
ORANGE='\033[38;5;208m'
NC='\033[0m' # No Color

render_and_save_table() {
    local filename="$1"
    local output_log="$2"
    local -n data_ref="$3"

    local label_width=35
    local value_width=55
    local total_width=$((label_width + value_width + 7))
    local pad_width=$((total_width - 33))

    {
        printf "+%0.s" $(seq 1 $total_width) ; echo "+"
        printf "| OMNIVOROUS METADATA HARVEST: %-${pad_width}s |\n" "$filename"
        printf "+%0.s" $(seq 1 $total_width) ; echo "+"
        printf "| %-${label_width}s | %-${value_width}s |\n" "METADATA LABEL" "PARSED VALUE DATA"
        printf "+%0.s" $(seq 1 $total_width) ; echo "+"

        for key in $(echo "${!data_ref[@]}" | tr ' ' '\n' | sort -u); do
            local clean_val=$(echo "${data_ref[$key]}" | tr -d '\r\n' | xargs)
            [ -z "$clean_val" ] && continue
            
            if [ ${#clean_val} -gt $value_width ]; then
                clean_val="${clean_val:0:$((value_width - 3))}..."
            fi
            
            printf "| %-${label_width}s | %-${value_width}s |\n" "$(echo "$key" | tr '_' ' ' | cut -c1-$label_width)" "$clean_val"
        done

        printf "+%0.s" $(seq 1 $total_width) ; echo "+"
        echo -e "\n"
    } > "$output_log"

    echo -e "${ORANGE}$(cat "$output_log")${NC}"
    echo -e "Saved complete specifications to: ${ORANGE}$output_log${NC}\n"
}

# Core Logic
declare -a files

echo -e "${ORANGE}=== Max-Yield Structural Metadata Harvester ===${NC}"
echo "Enter paths for up to 5 files. File 1 is required; press Enter to skip optionals."

while true; do
    read -r -p "Enter absolute or relative path for File 1 (Required): " entry
    if [ -z "$entry" ]; then
        echo "Error: File 1 cannot be empty."
    elif [ ! -f "$entry" ]; then
        echo "Error: '$entry' is not a valid file. Try again."
    else
        files+=("$entry")
        break
    fi
done

for i in {2..5}; do
    while true; do
        read -r -p "Enter path for File $i (Optional - press Enter to skip): " entry
        if [ -z "$entry" ]; then
            echo -e "${ORANGE}[+] Finalizing file processing queue...${NC}"
            break 2
        fi
        if [ ! -f "$entry" ]; then
            echo "Error: '$entry' is not a valid file. Try again."
        else
            files+=("$entry")
            break
        fi
    done
done

echo -e "\n${ORANGE}[+] Carving deeply nested internal application metadata dictionaries...${NC}\n"

# Advanced Regex String Definitions
regex_pdf_info='\/([A-Za-z0-9]+)[[:space:]]*\(([^)]+)\)'
regex_xml_tag='<([A-Za-z0-9:]+)>([^<]+)</[A-Za-z0-9:]+>'
regex_exif_str='(Camera|Software|Hardware|Model|Artist|Copyright|DateTime)[[:space:]]*:[[:space:]]*(.*)'

for file in "${files[@]}"; do
    filename=$(basename "$file")
    output_log="${filename}_metadata.txt"
    
    declare -A metadata_matrix

    # --- LEVEL 1: ABSOLUTE VFS & HARDWARE LAYER ---
    metadata_matrix["File_Name"]="$filename"
    metadata_matrix["Size_Bytes"]=$(stat -c "%s" "$file" 2>/dev/null)
    metadata_matrix["POSIX_Perms"]=$(stat -c "%A" "$file" 2>/dev/null)
    metadata_matrix["Inode_Addr"]=$(stat -c "%i" "$file" 2>/dev/null)
    metadata_matrix["Owner_UID_User"]="$(stat -c "%u" "$file" 2>/dev/null) ($(stat -c "%U" "$file" 2>/dev/null))"
    metadata_matrix["Group_GID_Name"]="$(stat -c "%g" "$file" 2>/dev/null) ($(stat -c "%G" "$file" 2>/dev/null))"
    metadata_matrix["MIME_Type"]=$(file -b --mime-type "$file" 2>/dev/null)
    metadata_matrix["MIME_Encoding"]=$(file -b --mime-encoding "$file" 2>/dev/null)

    # --- LEVEL 2: UN-CUT CONTAINER SPECIFICATIONS ---
    # -k tells file not to stop at the first match; --raw preserves unprintable parsing blocks
    extended_specs=$(file -b -k --raw "$file" 2>/dev/null)
    IFS=',' read -ra ADDR <<< "$extended_specs"
    idx=1
    for spec in "${ADDR[@]}"; do
        clean_spec=$(echo "$spec" | xargs)
        if [ ! -z "$clean_spec" ]; then
            metadata_matrix["Container_Spec_$(printf "%02d" $idx)"]="$clean_spec"
            idx=$((idx + 1))
        fi
    done

    # --- LEVEL 3: DEEP MEMORY STRINGS CARVING (ASCII & UTF-16) ---
    while IFS= read -r line; do
        # 1. Capture ALL native PDF dictionary pairs (e.g., /Title, /Author, /URI, /Registry)
        if [[ "$line" =~ $regex_pdf_info ]]; then
            # Convert first letter to uppercase for clean labeling
            label_name=$(echo "${BASH_REMATCH[1]}" | awk '{print upbringing, ucfirst($0)}' ORS='' )
            metadata_matrix["Doc_${BASH_REMATCH[1]}"]="${BASH_REMATCH[2]}"
        fi
        # 2. Capture general XMP / Office XML namespace fields
        if [[ "$line" =~ $regex_xml_tag ]]; then
            clean_key=$(echo "${BASH_REMATCH[1]}" | tr -cd 'A-Za-z0-9_:')
            # If it has a colon namespace, split it cleanly
            if [[ "$clean_key" =~ : ]]; then
                ns_key=$(echo "$clean_key" | cut -d: -f2)
                metadata_matrix["XML_${ns_key}"]="${BASH_REMATCH[2]}"
            else
                metadata_matrix["XML_${clean_key}"]="${BASH_REMATCH[2]}"
            fi
        fi
        # 3. Capture embedded media/EXIF strings
        if [[ "$line" =~ $regex_exif_str ]]; then
            metadata_matrix["Media_${BASH_REMATCH[1]}"]="${BASH_REMATCH[2]}"
        fi
    done < <(strings -n 4 -e a "$file" 2>/dev/null)

    # --- LEVEL 4: MEDIA ID3V2 / EXIF BINARY OFFSET SCANNER ---
    # Directly inspect byte steps for common formats
    magic_hex=$(od -An -N4 -tx1 "$file" | tr -d ' \n')
    case "${magic_hex:0:6}" in
        "494433") # ID3v2 Audio Match (MP3)
            metadata_matrix["Audio_Structure"]="ID3v2 Container"
            # Read tag frame headers natively
            title_block=$(strings "$file" | grep -aE '^TIT2' | head -n 1 | cut -c5-35 | tr -cd '[:print:]')
            artist_block=$(strings "$file" | grep -aE '^TPE1' | head -n 1 | cut -c5-35 | tr -cd '[:print:]')
            [ ! -z "$title_block" ] && metadata_matrix["ID3_Track_Title"]="$title_block"
            [ ! -z "$artist_block" ] && metadata_matrix["ID3_Track_Artist"]="$artist_block"
            ;;
    esac

    # Render data layout
    render_and_save_table "$filename" "$output_log" metadata_matrix
done