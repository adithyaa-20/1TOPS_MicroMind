class c_1701049_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701049_6;
    c_1701049_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1x01zz10x1zxx0xzzxxx100xxxzx0xxxzzzxzxzzxzzzzzxzzxzxxzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
