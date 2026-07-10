class c_1701033_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701033_6;
    c_1701033_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111100zxzz01xzx111zz00x0zxx1z0z1zxzxzzzzzzzzzxzzzzzzzxxxzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
