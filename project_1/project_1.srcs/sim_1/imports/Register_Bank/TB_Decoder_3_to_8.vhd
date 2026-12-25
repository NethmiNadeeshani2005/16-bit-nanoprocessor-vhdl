library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Decoder_3_to_8 is
end TB_Decoder_3_to_8;

architecture Behavioral of TB_Decoder_3_to_8 is

    component Decoder_3_to_8
        Port (
            I  : in  STD_LOGIC_VECTOR (2 downto 0);
            Y0 : out STD_LOGIC;
            Y1 : out STD_LOGIC;
            Y2 : out STD_LOGIC;
            Y3 : out STD_LOGIC;
            Y4 : out STD_LOGIC;
            Y5 : out STD_LOGIC;
            Y6 : out STD_LOGIC;
            Y7 : out STD_LOGIC
        );
    end component;

    signal I_tb : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Y_tb : STD_LOGIC_VECTOR (7 downto 0);

begin

    UUT : Decoder_3_to_8
        port map (
            I  => I_tb,
            Y0 => Y_tb(0),
            Y1 => Y_tb(1),
            Y2 => Y_tb(2),
            Y3 => Y_tb(3),
            Y4 => Y_tb(4),
            Y5 => Y_tb(5),
            Y6 => Y_tb(6),
            Y7 => Y_tb(7)
        );

    stim_proc : process
        variable expected : STD_LOGIC_VECTOR (7 downto 0);
    begin
        for idx in 0 to 7 loop
            I_tb <= std_logic_vector(to_unsigned(idx, 3));
            wait for 20 ns;

            expected      := (others => '0');
            expected(idx) := '1';

            assert (Y_tb = expected)
                report "TB_Decoder_3_to_8 failed for I=" & integer'image(idx)
                severity error;
        end loop;

        report "TB_Decoder_3_to_8 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
