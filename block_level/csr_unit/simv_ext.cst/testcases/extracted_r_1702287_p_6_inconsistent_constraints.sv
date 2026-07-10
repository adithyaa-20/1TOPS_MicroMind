class c_1702287_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702287_6;
    c_1702287_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x01x0xxx1z11xzx0101100z1001x11zxxxxzxzxxzzxzxzxzxzzxzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
