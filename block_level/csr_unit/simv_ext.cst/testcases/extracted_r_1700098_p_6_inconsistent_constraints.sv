class c_1700098_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700098_6;
    c_1700098_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzxzx0zzx0zz000100100xxx000z00xzxxzxxzzzxxxxxzzzzzzxzxxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
