class c_1704740_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704740_6;
    c_1704740_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz1001zzx1z0zx0zz0zxzx01xxzzz01xzzzxzxxzzzzzzzxxxxzxxzxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
