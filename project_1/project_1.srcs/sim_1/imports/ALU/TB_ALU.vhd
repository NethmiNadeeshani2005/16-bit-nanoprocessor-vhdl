library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_ALU is
end TB_ALU;

architecture Behavioral of TB_ALU is

    component ALU
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            ALU_Op   : in  STD_LOGIC_VECTOR (3 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal ALU_Op_tb   : STD_LOGIC_VECTOR (3 downto 0) := "0000";
    signal Result_tb   : STD_LOGIC_VECTOR (15 downto 0);
    signal Carry_tb    : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;
    signal Div_Zero_tb : STD_LOGIC;

begin

    UUT : ALU
        port map (
            A        => A_tb,
            B        => B_tb,
            ALU_Op   => ALU_Op_tb,
            Result   => Result_tb,
            Carry    => Carry_tb,
            Overflow => Overflow_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb,
            Div_Zero => Div_Zero_tb
        );

    stim_proc : process
        procedure check_alu (
            op_val  : STD_LOGIC_VECTOR (3 downto 0);
            a_val   : STD_LOGIC_VECTOR (15 downto 0);
            b_val   : STD_LOGIC_VECTOR (15 downto 0);
            exp_res : STD_LOGIC_VECTOR (15 downto 0);
            exp_c   : STD_LOGIC;
            exp_v   : STD_LOGIC;
            exp_z   : STD_LOGIC;
            exp_n   : STD_LOGIC;
            exp_dz  : STD_LOGIC;
            label_s : string
        ) is
        begin
            ALU_Op_tb <= op_val;
            A_tb      <= a_val;
            B_tb      <= b_val;
            wait for 20 ns;
            assert (Result_tb = exp_res and
                    Carry_tb = exp_c and
                    Overflow_tb = exp_v and
                    Zero_tb = exp_z and
                    Negative_tb = exp_n and
                    Div_Zero_tb = exp_dz)
                report "TB_ALU failed: " & label_s
                severity error;
        end procedure;
    begin
        check_alu("0000", x"0064", x"00FA", x"015E", '0', '0', '0', '0', '0', "ADD 100 + 250");
        check_alu("0000", x"FFFF", x"0001", x"0000", '1', '0', '1', '0', '0', "ADD -1 + 1");
        check_alu("0000", x"7FFF", x"0001", x"8000", '0', '1', '0', '1', '0', "ADD 32767 + 1 overflow");

        check_alu("0001", x"0032", x"0032", x"0000", '1', '0', '1', '0', '0', "SUB 50 - 50");
        check_alu("0001", x"0005", x"000C", x"FFF9", '0', '0', '0', '1', '0', "SUB 5 - 12");
        check_alu("0001", x"8000", x"0001", x"7FFF", '1', '1', '0', '0', '0', "SUB -32768 - 1 overflow");

        check_alu("0010", x"FFF4", x"000A", x"FF88", '0', '0', '0', '1', '0', "MUL -12 * 10");
        check_alu("0010", x"FF38", x"00C8", x"E3C0", '0', '1', '0', '1', '0', "MUL -200 * 200 sign-preserved overflow");

        check_alu("0011", x"FFE7", x"0004", x"FFFA", '0', '0', '0', '1', '0', "DIV -25 / 4");
        check_alu("0011", x"0032", x"0000", x"0000", '0', '0', '0', '0', '1', "DIV 50 / 0");
        check_alu("0011", x"8000", x"FFFF", x"8000", '0', '1', '0', '1', '0', "DIV -32768 / -1 overflow");

        check_alu("0100", x"FF0F", x"0FF0", x"0F00", '0', '0', '0', '0', '0', "AND FF0F & 0FF0");
        check_alu("0100", x"AAAA", x"5555", x"0000", '0', '0', '1', '0', '0', "AND zero");

        check_alu("0101", x"8000", x"0005", x"8005", '0', '0', '0', '1', '0', "OR negative MSB");
        check_alu("0110", x"1234", x"1234", x"0000", '0', '0', '1', '0', '0', "XOR zero");
        check_alu("0111", x"7FFF", x"FFFF", x"8000", '0', '0', '0', '1', '0', "NOT 7FFF -> 8000");
        check_alu("0111", x"FFFF", x"0000", x"0000", '0', '0', '1', '0', '0', "NOT FFFF -> 0000");

        check_alu("1111", x"1234", x"5678", x"0000", '0', '0', '0', '0', '0', "Unused ALU_Op 1111");

        report "TB_ALU completed successfully" severity note;
        wait;
    end process;

end Behavioral;
