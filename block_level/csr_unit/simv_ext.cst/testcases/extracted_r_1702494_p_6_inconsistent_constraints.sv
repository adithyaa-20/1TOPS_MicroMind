class c_1702494_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702494_6;
    c_1702494_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx000z10111zz1101x010xzzx0xx10xzzzxxxzxzzzxzxzxxzzzzxzxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
