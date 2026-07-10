class c_1704801_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704801_6;
    c_1704801_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11011z00111100x0x1xxzx0xz011x0xzxzxzxzxxxxzxzxzzxxxzzxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
