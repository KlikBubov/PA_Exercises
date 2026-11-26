--
-- VHDL Architecture work.alu_decoder_wrapper.behavioral
--
-- Created:
-- by - burovkli.student (paulchen.Informatik.TU-Cottbus.DE)
-- at - 10:37:29 11/25/26
--
-- using Mentor Graphics HDL Designer(TM) 2020.1 Built on 20 Jan 2020 at 19:35:24
--
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.pkg_alu.ALL;

ENTITY alu_decoder_wrapper IS
	PORT (
		-- inputs
		i_A_wrap : IN std_logic_vector(31 DOWNTO 0);
		i_B_wrap : IN std_logic_vector(31 DOWNTO 0);
		i_encoded_instr_wrap : IN std_logic_vector(31 DOWNTO 0); 
 
		-- outputs
		output_wrap : OUT std_logic_vector(31 DOWNTO 0);
		cmp_lt_wrap : OUT std_logic;
		cmp_eq_wrap : OUT std_logic;
		cmp_gt_wrap : OUT std_logic
	);
END ENTITY alu_decoder_wrapper;

--
ARCHITECTURE behavioral OF alu_decoder_wrapper IS
	SIGNAL o_alusrc_wrap : std_logic;
	SIGNAL o_aluop_wrap : aluop;
	SIGNAL s_B_alu : std_logic_vector(31 DOWNTO 0);
BEGIN
	instr_decoder : ENTITY work.instr_decoder(behavioral)
		PORT MAP(
			i_encoded_instr => i_encoded_instr_wrap, 
			o_alusrc => o_alusrc_wrap, 
			o_aluop => o_aluop_wrap
		);
		
	alu : ENTITY work.alu(behavioral)
		PORT MAP(
			i_A => i_A_wrap, 
			i_B => s_B_alu, 
			alu_ctrl => o_aluop_wrap, 
			output => output_wrap, 
			cmp_lt => cmp_lt_wrap, 
			cmp_eq => cmp_eq_wrap, 
			cmp_gt => cmp_gt_wrap
		);
		
	execute : PROCESS (i_A_wrap, i_B_wrap, i_encoded_instr_wrap, o_alusrc_wrap)
	VARIABLE immediate_wrap : std_logic_vector(31 DOWNTO 0);
	VARIABLE opcode : std_logic_vector(6 DOWNTO 0);
	BEGIN
		opcode := i_encoded_instr_wrap(6 DOWNTO 0);
		CASE opcode IS
			-- U-type (LUI): imm = instr[31:12] & 000000000000
			WHEN "0110111" => 
				immediate_wrap := i_encoded_instr_wrap(31 DOWNTO 12) & "000000000000";
			-- B-type: imm[12]=31, imm[11]=7, imm[10:5]=30:25, imm[4:1]=11:8, imm[0]=0
			WHEN "1100011" => 
				immediate_wrap := (31 DOWNTO 13 => i_encoded_instr_wrap(31)) & 
				i_encoded_instr_wrap(31) & 
				i_encoded_instr_wrap(7) & 
				i_encoded_instr_wrap(30 DOWNTO 25) & 
				i_encoded_instr_wrap(11 DOWNTO 8) & 
				'0';
			-- I-type (LW)
			WHEN "0000011" => 
				immediate_wrap := (31 DOWNTO 12 => i_encoded_instr_wrap(31)) & 
				i_encoded_instr_wrap(31 DOWNTO 20);
			-- S-type (SW): imm[11:5]=31:25, imm[4:0]=11:7
			WHEN "0100011" => 
				immediate_wrap := (31 DOWNTO 12 => i_encoded_instr_wrap(31)) & 
				i_encoded_instr_wrap(31 DOWNTO 25) & 
				i_encoded_instr_wrap(11 DOWNTO 7);
			-- I-type (ALU immediate)
			WHEN "0010011" => 
				immediate_wrap := (31 DOWNTO 12 => i_encoded_instr_wrap(31)) & 
				i_encoded_instr_wrap(31 DOWNTO 20);
			-- R-type: immediate not used
			WHEN OTHERS => 
				immediate_wrap := (OTHERS => '0');
		END CASE;
		IF o_alusrc_wrap = '1' THEN
			s_B_alu <= immediate_wrap;
		ELSE
			s_B_alu <= i_B_wrap;
		END IF;
	END PROCESS;
END ARCHITECTURE behavioral;
