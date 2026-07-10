class c_1704210_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704210_6;
    c_1704210_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zxz1z01zz11xzx10010z0100z1111xzxxzzzzzzzxxzxxxxxxzzzzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
