class c_1703124_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703124_6;
    c_1703124_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10z1zxzx11z0xzzzxx0x0z1zzzz1101zxxxxzzxzxzxxzzxxxxzzxzzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
