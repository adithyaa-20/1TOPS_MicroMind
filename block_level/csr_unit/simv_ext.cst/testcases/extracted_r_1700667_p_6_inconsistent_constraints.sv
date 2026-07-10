class c_1700667_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700667_6;
    c_1700667_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01xxx0zzx110xxzz1x0xz1zxzx1xxzzzxzzxzzxxxzxxxzxxzzzxxxzxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
