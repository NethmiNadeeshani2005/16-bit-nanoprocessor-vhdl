library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Binary_to_BCD is
end TB_Binary_to_BCD;

architecture Behavioral of TB_Binary_to_BCD is

    component Binary_to_BCD
        Port (
            Binary_In     : in  STD_LOGIC_VECTOR (15 downto 0);
            Is_Neg        : out STD_LOGIC;
            Ten_Thousands : out STD_LOGIC_VECTOR (3 downto 0);
            Thousands     : out STD_LOGIC_VECTOR (3 downto 0);
            Hundreds      : out STD_LOGIC_VECTOR (3 downto 0);
            Tens          : out STD_LOGIC_VECTOR (3 downto 0);
            Ones          : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    signal Binary_In_tb     : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Is_Neg_tb        : STD_LOGIC;
    signal Ten_Thousands_tb : STD_LOGIC_VECTOR (3 downto 0);
    signal Thousands_tb     : STD_LOGIC_VECTOR (3 downto 0);
    signal Hundreds_tb      : STD_LOGIC_VECTOR (3 downto 0);
    signal Tens_tb          : STD_LOGIC_VECTOR (3 downto 0);
    signal Ones_tb          : STD_LOGIC_VECTOR (3 downto 0);

begin

    UUT : Binary_to_BCD
        port map (
            Binary_In     => Binary_In_tb,
            Is_Neg        => Is_Neg_tb,
            Ten_Thousands => Ten_Thousands_tb,
            Thousands     => Thousands_tb,
            Hundreds      => Hundreds_tb,
            Tens          => Tens_tb,
            Ones          => Ones_tb
        );

    stim_proc : process
        procedure check_val (
            val_in  : STD_LOGIC_VECTOR (15 downto 0);
            exp_neg : STD_LOGIC;
            e_tth   : integer;
            e_th    : integer;
            e_h     : integer;
            e_t     : integer;
            e_o     : integer;
            label_s : string
        ) is
        begin
            Binary_In_tb <= val_in;
            wait for 20 ns;
            assert (Is_Neg_tb = exp_neg and
                    Ten_Thousands_tb = std_logic_vector(to_unsigned(e_tth, 4)) and
                    Thousands_tb = std_logic_vector(to_unsigned(e_th, 4)) and
                    Hundreds_tb = std_logic_vector(to_unsigned(e_h, 4)) and
                    Tens_tb = std_logic_vector(to_unsigned(e_t, 4)) and
                    Ones_tb = std_logic_vector(to_unsigned(e_o, 4)))
                report "TB_Binary_to_BCD failed: " & label_s
                severity error;
        end procedure;
    begin
        check_val(x"0000", '0', 0, 0, 0, 0, 0, "0");
        check_val(std_logic_vector(to_signed(7, 16)), '0', 0, 0, 0, 0, 7, "7");
        check_val(std_logic_vector(to_signed(42, 16)), '0', 0, 0, 0, 4, 2, "42");
        check_val(std_logic_vector(to_signed(9999, 16)), '0', 0, 9, 9, 9, 9, "9999");
        check_val(std_logic_vector(to_signed(10000, 16)), '0', 1, 0, 0, 0, 0, "10000");
        check_val(std_logic_vector(to_signed(32767, 16)), '0', 3, 2, 7, 6, 7, "32767");
        check_val(std_logic_vector(to_signed(-1, 16)), '1', 0, 0, 0, 0, 1, "-1");
        check_val(std_logic_vector(to_signed(-508, 16)), '1', 0, 0, 5, 0, 8, "-508");
        check_val(std_logic_vector(to_signed(-999, 16)), '1', 0, 0, 9, 9, 9, "-999");
        check_val(std_logic_vector(to_signed(-1000, 16)), '1', 0, 1, 0, 0, 0, "-1000");
        check_val(x"8000", '1', 3, 2, 7, 6, 8, "-32768");

        report "TB_Binary_to_BCD completed successfully" severity note;
        wait;
    end process;

end Behavioral;
