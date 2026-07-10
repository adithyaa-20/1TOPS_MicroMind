class c_1702797_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702797_6;
    c_1702797_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzzx0111z0xx1x1xzx11xz00xx010zxxzzzzzzzxxxzxxzzzzxzzxxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
