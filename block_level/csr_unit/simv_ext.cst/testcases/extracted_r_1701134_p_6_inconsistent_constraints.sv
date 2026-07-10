class c_1701134_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701134_6;
    c_1701134_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx000z1z101101z11z1zzzzzzxzz11xxzxxxzzxxzxzxxxzxxxxxxxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
