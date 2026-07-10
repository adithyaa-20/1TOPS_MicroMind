class c_1705056_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705056_6;
    c_1705056_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxz011x1zzx0z00xzxx1zxz1zxz1xx1zzxzxzzxxxxxzxzzxxxxxxxzxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
