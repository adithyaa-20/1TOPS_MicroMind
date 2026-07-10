class c_1704222_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704222_6;
    c_1704222_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111xx10100xz1zz0x0zx010x0z0x1x0zzxzzxzxzzxzxxzzxzxxxzxxzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
