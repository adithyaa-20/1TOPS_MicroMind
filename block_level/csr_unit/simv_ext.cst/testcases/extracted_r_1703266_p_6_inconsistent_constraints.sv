class c_1703266_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703266_6;
    c_1703266_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x100z1zxx1011z0zzx000zxzz1xx0010zxzxzzzzzxxzzxzxxxxzxzxzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
