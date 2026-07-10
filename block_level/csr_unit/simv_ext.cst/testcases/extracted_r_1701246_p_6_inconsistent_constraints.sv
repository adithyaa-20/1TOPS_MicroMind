class c_1701246_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701246_6;
    c_1701246_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzzxx01000x1101xz1x1zxxx0z1z11xxzzxzzxxzxxzzzzxxzxxzzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
