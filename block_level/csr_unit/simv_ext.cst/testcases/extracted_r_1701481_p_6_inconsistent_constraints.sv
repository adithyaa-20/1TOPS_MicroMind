class c_1701481_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701481_6;
    c_1701481_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xzxz0xx11zz11zzz011x1x1x111z0xzzzxxzxxzxxzxxxxxzzzzxzzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
