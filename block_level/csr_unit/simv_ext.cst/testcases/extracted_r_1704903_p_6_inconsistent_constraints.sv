class c_1704903_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704903_6;
    c_1704903_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz110x1x11z10zxz1x100x1zxzx11xzzxzzzzxxxxxxxxxxxzxzxzxxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
