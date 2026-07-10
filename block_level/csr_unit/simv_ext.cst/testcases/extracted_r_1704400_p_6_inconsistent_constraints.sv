class c_1704400_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704400_6;
    c_1704400_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzzzzz1z0000z1z0x00zx0z0011x11zxxxxxxxxzxzzzxxzzzzxzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
