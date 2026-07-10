class c_1702597_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702597_6;
    c_1702597_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xx0z0z1z0xz11z1x010z01x110zxxxxxxzxxzzzzxzxzzxzxzzzzzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
