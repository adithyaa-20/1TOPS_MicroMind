class c_1703917_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703917_6;
    c_1703917_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxzx11z0x101xz000z0x10x10xx0zzzxzxzxzzxxxxzzxxzzxxxzxxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
