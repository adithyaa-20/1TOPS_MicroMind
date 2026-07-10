class c_1700168_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700168_6;
    c_1700168_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0x010xxx1zzxz0zz0x101x0zx100x1xxxzxzzzzxzxzxzxzxzxxxxxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
