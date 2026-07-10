class c_1702490_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702490_6;
    c_1702490_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z11xzx110x0x00xzz1x0x0z01x001xxzxxzzzzxzzzxzxxzzzzzzxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
