--
-- VHDL Architecture work.alu.behavioral
--
-- Created:
-- by - bmarc.UNKNOWN (LAPTOP-TS0CSSEU)
-- at - 08:42:53 10/ 1/2020
--
-- using Mentor Graphics HDL Designer(TM) 2020.3 Built on 12 Jul 2020 at 11:01:26
--
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE work.pkg_alu.ALL;
USE work.pkg_util.ALL;

ENTITY alu IS
	PORT (
		-- inputs
		i_A : IN std_logic_vector(31 DOWNTO 0);
		i_B : IN std_logic_vector(31 DOWNTO 0);
		alu_ctrl : IN aluop;

		-- outputs
		output : OUT std_logic_vector(31 DOWNTO 0);
		cmp_lt : OUT std_logic;
		cmp_eq : OUT std_logic;
		cmp_gt : OUT std_logic
	);
END ENTITY alu;

ARCHITECTURE behavioral OF alu IS
BEGIN
	update_output : PROCESS (i_A, i_B, alu_ctrl)
		VARIABLE samt : NATURAL RANGE 0 TO 31; -- This is the shift amount
	BEGIN
		samt := to_integer(unsigned(i_B(4 DOWNTO 0)));

		cmp_lt <= '0';
		cmp_eq <= '0';
		cmp_gt <= '0';

		REPORT "alu_ctrl = " & aluop'image(alu_ctrl) &
				" i_A = " & to_hstring(i_A) &
				" i_B = " & to_hstring(i_B) SEVERITY note;

		CASE alu_ctrl IS
			WHEN OP_ADD => 
				output <= std_logic_vector(signed(i_A) + signed(i_B));
			WHEN OP_SUB => 
				output <= std_logic_vector(signed(i_A) - signed(i_B));
				IF (signed(i_A) > signed(i_B)) THEN
					cmp_gt <= '1';
				ELSIF (signed(i_A) < signed(i_B)) THEN
					cmp_lt <= '1';
				ELSE
					cmp_eq <= '1';
				END IF;
			WHEN OP_SUBU => 
				output <= std_logic_vector(unsigned(i_A) - unsigned(i_B));
				IF (unsigned(i_A) > unsigned(i_B)) THEN
					cmp_gt <= '1';
				ELSIF (unsigned(i_A) < unsigned(i_B)) THEN
					cmp_lt <= '1';
				ELSE
					cmp_eq <= '1';
				END IF;
			WHEN OP_AND => 
				output <= i_A AND i_B;
			WHEN OP_OR => 
				output <= i_A OR i_B;
			WHEN OP_XOR => 
				output <= i_A XOR i_B;
			WHEN OP_NOT => 
				output <= NOT (i_A);
			WHEN OP_SRA => 
				output <= std_logic_vector(shift_right(signed(i_A), samt));
			WHEN OP_SRL => 
				output <= std_logic_vector(shift_right(unsigned(i_A), samt));
			WHEN OP_SLL => 
				output <= std_logic_vector(shift_left(unsigned(i_A), samt));
			WHEN OP_A => 
				output <= i_A;
			WHEN OP_B => 
				output <= i_B;
			WHEN OTHERS => 
				output <= (OTHERS => '0');
		END CASE;
	END PROCESS;
END ARCHITECTURE behavioral;
