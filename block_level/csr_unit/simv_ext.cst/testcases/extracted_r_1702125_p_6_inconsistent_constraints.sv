class c_1702125_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702125_6;
    c_1702125_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx1z000011011z1z0zxxxx010zx01zxzxxzxzxzzzxxxxzzxxxzzxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
