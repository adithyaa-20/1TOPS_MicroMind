class c_1704768_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704768_6;
    c_1704768_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzz0001zzzx00zzx101011xxz1z00zxzxxzzzxxzzxzzzzxzxzxxzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
