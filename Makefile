IVERILOG ?= iverilog
VVP ?= vvp
VERILOG_FLAGS ?= -g2012 -Wall
BUILD_DIR ?= build
PROCESSOR_SOURCE := IITK-MIPS Processor/Code.v

.PHONY: all test test-bubble test-characterization clean

all: test

test: test-bubble test-characterization

test-bubble: $(BUILD_DIR)/mips-bubble.vvp
	$(VVP) $<

test-characterization: $(BUILD_DIR)/mips-characterization.vvp
	$(VVP) $<

$(BUILD_DIR)/mips-bubble.vvp: IITK-MIPS\ Processor/Code.v IITK-MIPS\ Processor/Processor_bubble_tb.v
	mkdir -p $(BUILD_DIR)
	$(IVERILOG) $(VERILOG_FLAGS) -s processor_bubble_tb -o $@ "$(PROCESSOR_SOURCE)" "IITK-MIPS Processor/Processor_bubble_tb.v"

$(BUILD_DIR)/mips-characterization.vvp: IITK-MIPS\ Processor/Code.v IITK-MIPS\ Processor/Processor_characterization_tb.v
	mkdir -p $(BUILD_DIR)
	$(IVERILOG) $(VERILOG_FLAGS) -s processor_characterization_tb -o $@ "$(PROCESSOR_SOURCE)" "IITK-MIPS Processor/Processor_characterization_tb.v"

clean:
	rm -rf $(BUILD_DIR)
