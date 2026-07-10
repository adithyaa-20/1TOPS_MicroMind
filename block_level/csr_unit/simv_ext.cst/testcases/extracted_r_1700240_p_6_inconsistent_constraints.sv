class c_1700240_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700240_6;
    c_1700240_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1xx0z010zz1xz101zzzz1z01z11zzxxzzxxzzzzzzzzxzzzzzzzxzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
