class c_1702627_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702627_6;
    c_1702627_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx1x0zxz10xxzx0zzx010xzzx1xz10xxxxzxzzzzzzzzzxxzzzzxxzzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
