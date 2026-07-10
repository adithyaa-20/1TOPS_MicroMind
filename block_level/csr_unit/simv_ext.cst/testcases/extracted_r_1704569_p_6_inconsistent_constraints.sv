class c_1704569_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704569_6;
    c_1704569_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxzz0z1x1xx011x1zzxz0zx00z011xxxxzxxzzzzzxzxxxxzzzzzxzxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
