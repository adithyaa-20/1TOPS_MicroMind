class c_275_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_275_5;
    c_275_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x000z1100zx1z1x00x1z100xzx1x01zxxxxzzzzxzxxzzxzxzxxzzxzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
