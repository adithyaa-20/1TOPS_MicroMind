class c_1700768_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700768_6;
    c_1700768_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1xz0110xz011001xxzxxxxz111z10zzxzxxxxxzzzxzxzxxzzxxxxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
