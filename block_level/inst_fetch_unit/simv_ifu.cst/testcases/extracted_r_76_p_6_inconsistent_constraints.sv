class c_76_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_76_6;
    c_76_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x0z001111z0xzx1x1z0x10z100xzx1xzzxxzzxxzzxxzzxxxxzzzxxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
