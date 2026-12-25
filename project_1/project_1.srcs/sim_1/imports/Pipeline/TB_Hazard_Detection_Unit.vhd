library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Hazard_Detection_Unit is
end TB_Hazard_Detection_Unit;

architecture Behavioral of TB_Hazard_Detection_Unit is

    component Hazard_Detection_Unit
        Port (
            Branch_Taken : in  STD_LOGIC;
            Jump_Taken   : in  STD_LOGIC;
            Stall_Req    : in  STD_LOGIC;
            PC_En        : out STD_LOGIC;
            IF_ID_En     : out STD_LOGIC;
            IF_ID_Flush  : out STD_LOGIC;
            ID_EX_En     : out STD_LOGIC;
            ID_EX_Flush  : out STD_LOGIC
        );
    end component;

    signal Branch_Taken_tb : STD_LOGIC := '0';
    signal Jump_Taken_tb   : STD_LOGIC := '0';
    signal Stall_Req_tb    : STD_LOGIC := '0';
    signal PC_En_tb        : STD_LOGIC;
    signal IF_ID_En_tb     : STD_LOGIC;
    signal IF_ID_Flush_tb  : STD_LOGIC;
    signal ID_EX_En_tb     : STD_LOGIC;
    signal ID_EX_Flush_tb  : STD_LOGIC;

begin

    UUT : Hazard_Detection_Unit
        port map (
            Branch_Taken => Branch_Taken_tb,
            Jump_Taken   => Jump_Taken_tb,
            Stall_Req    => Stall_Req_tb,
            PC_En        => PC_En_tb,
            IF_ID_En     => IF_ID_En_tb,
            IF_ID_Flush  => IF_ID_Flush_tb,
            ID_EX_En     => ID_EX_En_tb,
            ID_EX_Flush  => ID_EX_Flush_tb
        );

    stim_proc : process
        procedure check_case (
            br      : STD_LOGIC;
            jmp     : STD_LOGIC;
            stl     : STD_LOGIC;
            e_pce   : STD_LOGIC;
            e_ife   : STD_LOGIC;
            e_iff   : STD_LOGIC;
            e_ide   : STD_LOGIC;
            e_idf   : STD_LOGIC;
            label_s : string
        ) is
        begin
            Branch_Taken_tb <= br;
            Jump_Taken_tb   <= jmp;
            Stall_Req_tb    <= stl;
            wait for 20 ns;
            assert (PC_En_tb = e_pce and IF_ID_En_tb = e_ife and
                    IF_ID_Flush_tb = e_iff and ID_EX_En_tb = e_ide and
                    ID_EX_Flush_tb = e_idf)
                report "TB_Hazard_Detection_Unit failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case('0', '0', '0', '1', '1', '0', '1', '0', "Normal execution");
        check_case('1', '0', '0', '1', '1', '1', '1', '1', "Branch taken flush");
        check_case('0', '1', '0', '1', '1', '1', '1', '1', "Jump taken flush");
        check_case('0', '0', '1', '0', '0', '0', '1', '1', "Stall freeze PC/IF_ID and bubble ID_EX");
        check_case('1', '1', '1', '0', '0', '0', '1', '1', "Stall priority over redirect");

        report "TB_Hazard_Detection_Unit completed successfully" severity note;
        wait;
    end process;

end Behavioral;
