class c_1705102_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705102_6;
    c_1705102_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z1xzx1z01xz01z01xx11xx1xz0z1zzxzzzxzxzxzxxxzzxzzzxxxxzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
