class c_1701696_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701696_6;
    c_1701696_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx11z010x1100z0z00z0x10z0xzxz10zzxxxzxzzxxzxxxxxxxxzzxxzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
