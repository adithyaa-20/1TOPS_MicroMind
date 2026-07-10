class c_1700619_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700619_6;
    c_1700619_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz01x1zz00zxxz00z0xzx0z0zzz11zzxzzzxxxxxxxxzxxxzxzxzzxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
