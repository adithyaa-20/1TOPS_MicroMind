class c_1703290_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703290_6;
    c_1703290_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz10x101zxx01xzzz0111z1xx0xz11zzzzxzzxxxzzxxzzxzzxxzxzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
