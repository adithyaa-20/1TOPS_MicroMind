class c_1701884_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701884_6;
    c_1701884_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11111z1x0001011x1xxz1zx1zz10x0xzxxxxzzxxxxxzxzxzxzzxxzxzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
