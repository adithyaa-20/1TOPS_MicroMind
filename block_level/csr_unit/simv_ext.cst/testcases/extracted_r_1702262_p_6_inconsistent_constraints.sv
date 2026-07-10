class c_1702262_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702262_6;
    c_1702262_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx000z0z0zz11110zz1zzz0xx111xzzzxxxzxxxxzzxxzzxxxxxxzxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
