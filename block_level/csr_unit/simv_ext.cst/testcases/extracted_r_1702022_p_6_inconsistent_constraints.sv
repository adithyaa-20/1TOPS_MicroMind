class c_1702022_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702022_6;
    c_1702022_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0z0zxz100z000x111z0xx110zx11xzxzzzxxzzzzxxzzzxzxzzzzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
