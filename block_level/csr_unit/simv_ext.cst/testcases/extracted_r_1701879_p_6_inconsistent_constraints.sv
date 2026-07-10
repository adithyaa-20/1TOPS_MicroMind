class c_1701879_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701879_6;
    c_1701879_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1001zzzx101x011z1zz111xz0111zzxzxxzzxzxzxxxxxxzzxxzzzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
