class c_1705017_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705017_6;
    c_1705017_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz0z111zx001x0zzx10z110xx11x11xxxxxxzxzzzxzxxxxzzzzzzxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
