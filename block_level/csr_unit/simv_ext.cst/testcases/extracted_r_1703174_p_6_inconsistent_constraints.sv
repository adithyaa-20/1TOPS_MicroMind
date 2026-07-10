class c_1703174_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703174_6;
    c_1703174_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxx0000100x1011xxz11zzx0zzxzx01zzzzxzxxzzxzxxzxxzxzxxxxxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
