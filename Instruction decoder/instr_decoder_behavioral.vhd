--
-- VHDL Architecture work.instr_decoder.behavioral
--
-- Created:
-- by - bmarc.UNKNOWN (LAPTOP-TS0CSSEU)
-- at - 10:15:45 10/ 1/2020
--
-- using Mentor Graphics HDL Designer(TM) 2020.3 Built on 12 Jul 2020 at 11:01:26
--
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

USE work.pkg_riscv_insts.ALL;
USE work.pkg_alu.ALL;

ENTITY instr_decoder IS
	PORT (
		i_encoded_instr : IN std_logic_vector(31 DOWNTO 0);

		o_decoded_instr : OUT t_riscv_inst;
		o_branch : OUT std_logic;
		o_memrd : OUT std_logic;
		o_memwr : OUT std_logic;
		o_mem2reg : OUT std_logic;
		o_regwr : OUT std_logic;
		o_alusrc : OUT std_logic;
		o_aluop : OUT aluop
	);
END ENTITY instr_decoder;

--
ARCHITECTURE behavioral OF instr_decoder IS
	SIGNAL opcode : std_logic_vector(6 DOWNTO 0);
	SIGNAL funct3 : std_logic_vector(2 DOWNTO 0);
	SIGNAL funct7 : std_logic_vector(6 DOWNTO 0);

	SIGNAL s_decoded_instr : t_riscv_inst;

	SIGNAL s_branch : std_logic;
	SIGNAL s_memrd : std_logic;
	SIGNAL s_memwr : std_logic;
	SIGNAL s_mem2reg : std_logic;
	SIGNAL s_regwr : std_logic;
	SIGNAL s_alusrc : std_logic;
	SIGNAL s_aluop : aluop;

BEGIN
	opcode <= i_encoded_instr(6 DOWNTO 0);
	funct3 <= i_encoded_instr(14 DOWNTO 12);
	funct7 <= i_encoded_instr(31 DOWNTO 25);

	p_decode : PROCESS (opcode, funct3, funct7)
	BEGIN
		IF opcode = "0110111" THEN
			s_decoded_instr <= INST_LUI;

		ELSIF opcode = "1100011" AND funct3 = "000" THEN
			s_decoded_instr <= INST_BEQ;
		ELSIF opcode = "1100011" AND funct3 = "100" THEN
			s_decoded_instr <= INST_BLT;
		ELSIF opcode = "1100011" AND funct3 = "101" THEN
			s_decoded_instr <= INST_BGE;

		ELSIF opcode = "0000011" AND funct3 = "010" THEN
			s_decoded_instr <= INST_LW;
		ELSIF opcode = "0100011" AND funct3 = "010" THEN
			s_decoded_instr <= INST_SW;

		ELSIF opcode = "0010011" AND funct3 = "000" THEN
			s_decoded_instr <= INST_ADDI;
		ELSIF opcode = "0010011" AND funct3 = "010" THEN
			s_decoded_instr <= INST_SLTI;
		ELSIF opcode = "0010011" AND funct3 = "011" THEN
			s_decoded_instr <= INST_SLTIU;
		ELSIF opcode = "0010011" AND funct3 = "100" THEN
			s_decoded_instr <= INST_XORI;
		ELSIF opcode = "0010011" AND funct3 = "110" THEN
			s_decoded_instr <= INST_ORI;
		ELSIF opcode = "0010011" AND funct3 = "111" THEN
			s_decoded_instr <= INST_ANDI;

		ELSIF opcode = "0010011" AND funct3 = "001" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SLLI;
		ELSIF opcode = "0010011" AND funct3 = "101" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SRLI;
		ELSIF opcode = "0010011" AND funct3 = "101" AND funct7 = "0100000" THEN
			s_decoded_instr <= INST_SRAI;

		ELSIF opcode = "0110011" AND funct3 = "000" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_ADD;
		ELSIF opcode = "0110011" AND funct3 = "000" AND funct7 = "0100000" THEN
			s_decoded_instr <= INST_SUB;
		ELSIF opcode = "0110011" AND funct3 = "001" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SLL;
		ELSIF opcode = "0110011" AND funct3 = "010" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SLT;
		ELSIF opcode = "0110011" AND funct3 = "011" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SLTU;
		ELSIF opcode = "0110011" AND funct3 = "100" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_XOR;
		ELSIF opcode = "0110011" AND funct3 = "101" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_SRL;
		ELSIF opcode = "0110011" AND funct3 = "101" AND funct7 = "0100000" THEN
			s_decoded_instr <= INST_SRA;
		ELSIF opcode = "0110011" AND funct3 = "110" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_OR;
		ELSIF opcode = "0110011" AND funct3 = "111" AND funct7 = "0000000" THEN
			s_decoded_instr <= INST_AND;

		ELSE
			s_decoded_instr <= INST_UNDEFINED;
		END IF;
	END PROCESS;

	output : PROCESS (s_decoded_instr)
	BEGIN
		s_branch <= '0';
		s_memrd <= '0';
		s_memwr <= '0';
		s_mem2reg <= '0';
		s_regwr <= '0';
		s_alusrc <= '0';
		s_aluop <= OP_A;
		IF is_AL(s_decoded_instr) THEN
			s_regwr <= '1';

			IF NOT is_AL_R(s_decoded_instr) THEN
				s_alusrc <= '1';
				REPORT "alusrc set to 1" SEVERITY note;
			END IF;
		ELSIF s_decoded_instr = INST_LW THEN
			s_alusrc <= '1';
			s_memrd <= '1';
			s_mem2reg <= '1';
			s_regwr <= '1';
		ELSIF s_decoded_instr = INST_SW THEN
			s_alusrc <= '1';
			s_memwr <= '1';
		ELSIF is_branch(s_decoded_instr) THEN
			s_branch <= '1';
		END IF;

		-- Assign s_aluop
		CASE s_decoded_instr IS
			WHEN INST_LUI => 
				s_aluop <= OP_B;

			WHEN INST_BEQ => 
				s_aluop <= OP_SUB;
			WHEN INST_BLT => 
				s_aluop <= OP_SUB;
			WHEN INST_BGE => 
				s_aluop <= OP_SUB;

				-- Memory operations
			WHEN INST_LW => 
				s_aluop <= OP_ADD;
			WHEN INST_SW => 
				s_aluop <= OP_ADD;

				-- Immediate operations
				-- I-type
			WHEN INST_ADD => 
				s_aluop <= OP_ADD;
			WHEN INST_ADDI => 
				s_aluop <= OP_ADD;
			WHEN INST_SUB => 
				s_aluop <= OP_SUB;

			WHEN INST_AND => 
				s_aluop <= OP_AND;
			WHEN INST_ANDI => 
				s_aluop <= OP_AND;
			WHEN INST_OR => 
				s_aluop <= OP_OR;
			WHEN INST_ORI => 
				s_aluop <= OP_OR;
			WHEN INST_XOR => 
				s_aluop <= OP_XOR;
			WHEN INST_XORI => 
				s_aluop <= OP_XOR;

			WHEN INST_SLL => 
				s_aluop <= OP_SLL;
			WHEN INST_SLLI => 
				s_aluop <= OP_SLL;
			WHEN INST_SRA => 
				s_aluop <= OP_SRA;
			WHEN INST_SRAI => 
				s_aluop <= OP_SRA;
			WHEN INST_SRL => 
				s_aluop <= OP_SRL;
			WHEN INST_SRLI => 
				s_aluop <= OP_SRL;

			WHEN INST_SLT => 
				s_aluop <= OP_SUB;
			WHEN INST_SLTI => 
				s_aluop <= OP_SUB;
			WHEN INST_SLTU => 
				s_aluop <= OP_SUBU;
			WHEN INST_SLTIU => 
				s_aluop <= OP_SUBU;

			WHEN INST_UNDEFINED => 
				s_aluop <= OP_ADD;
		END CASE;
	END PROCESS;

	o_decoded_instr <= s_decoded_instr;
	o_branch <= s_branch;
	o_memrd <= s_memrd;
	o_memwr <= s_memwr;
	o_mem2reg <= s_mem2reg;
	o_regwr <= s_regwr;
	o_alusrc <= s_alusrc;
	o_aluop <= s_aluop;

END ARCHITECTURE behavioral;
