Meta Extractor
An aggressive, zero-dependency, pure Bash asset forensics tool designed to carve deep structural metadata from files. By bypassing high-level application shells and third-party forensics suites, this script acts as an active binary investigator—utilizing low-level POSIX primitives, native byte stream redirectors, and multi-encoding regex carvers to map the internal architecture of target files.

Technical Architecture & Extraction Vectors
The extractor operates across four distinct system layers to ensure exhaustive data retrieval without corrupting file states:

• Layer 1: Absolute VFS & Hardware Mapping (stat) Queries the Linux Virtual File System directly to pull hardware-level markers including block allocations, exact size limits, filesystem tracking addresses (Inodes), ownership identifiers (UID/GID), and chronological system timestamps.
• Layer 2: Multi-Pass Container Specification (file -k --raw) Forces the native magic-bytes engine to execute a non-terminating format search. By passing the raw parameter, it prevents the shell from dropping unprintable data tokens, exposing nested configurations or historic container layers.
• Layer 3: Asynchronous Wide-Character Carving (strings -e a) Pipes the file's binary stream through an multi-encoding parser capable of scanning both 8-bit ASCII and 16-bit wide character schemas (UTF-16LE / UTF-16BE). This allows the internal regex arrays to capture hidden metadata variables inside modern Microsoft Office (.docx), Apple formats, and PDF dictionary streams (/Info, /Registry, /URI).
• Layer 4: Direct Binary Offset Scanning (od -tx1) Directly evaluates raw structural byte positions to parse complex target frames (such as audio container flags or executable layout models) right at the hexadecimal boundary.

System Requirements
• Operating System: Linux (Kernel 4.x or later recommended).
• Shell Interpreter: bash (Version 4.0 or higher).
• Core Primitives: stat, file, strings, od, awk, grep.
• Installation & Execution
• Clone or save the script to your local file layout (e.g., meta_extractor.sh).
• Elevate execution privileges via the chmod interface:

• chmod +x meta_extractor.sh
Execute the binary harness (Optionally use sudo to ensure target file access permissions on restricted directories):
• sudo ./meta_extractor.sh

Execution Parameters
• The program will prompt you for the exact path of File 1 (Mandatory).
• It will sequentially prompt you for Files 2 through 5 (Optional).
• To terminate the input queue early and process your current stack, simply press Enter on any optional file prompt.

Output Architecture
• Terminal Output: The engine renders the data maps directly to standard out using a dynamically sized table wrapped in a highly scan-optimized True Orange (ANSI 256-color index 208) terminal mask.
• Persistent Storage Logs: Every processed file generates a standalone, clean text report saved to the host directory using the naming convention:
• [original_filename]_metadata.txt
• These files contain the complete table structure, category identifiers, and values for permanent documentation.

Legal Statement & Liability Disclaimer
1. Terms of Use and Nature of Software
This software tool ("Max-Yield Structural Metadata Harvester") is provided strictly for educational, administrative, data verification, and digital forensics purposes. The user bears sole responsibility for verifying authorization limits prior to executing this script against target filesystems.

2. Absolute Disclaimer of Warranties
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES, OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT, OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

3. Absolute Assumption of Liability by User
The Developer assumes zero liability, no accountability, and no responsibility for any consequence, damage, or legal implication resulting from the utilization, misuse, execution, or modification of this software. This includes, but is not limited to:

Physical or logical data corruption, filesystem failure, or storage degradation.

The unauthorized extraction or handling of classified, proprietary, or personally identifiable information (PII).

System instability caused by heavy execution loops across massive target blocks.

By executing this program, you acknowledge an absolute, unrevocable agreement to hold the Developer completely harmless from any legal actions, claims, losses, or resource expenditure associated with its operation.