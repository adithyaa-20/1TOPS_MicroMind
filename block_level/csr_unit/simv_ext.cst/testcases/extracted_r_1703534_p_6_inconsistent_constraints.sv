class c_1703534_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703534_6;
    c_1703534_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110zx1x1001z01x0xx1xxx0110z0x1zxxxzxzzxzzzzxxxzzxxzxzxzxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
