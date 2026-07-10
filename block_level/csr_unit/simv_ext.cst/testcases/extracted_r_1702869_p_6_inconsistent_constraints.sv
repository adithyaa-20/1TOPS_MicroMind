class c_1702869_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702869_6;
    c_1702869_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010xz00x1xxz0x001z1z11zz0x11101xxxzxxzzxzxzzxzzxxxxxxxxxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
