class c_136_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_136_5;
    c_136_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zz1xzx101zx1z11x1x00z1z0z0xzzxxxxxzzzxzxxzxxxxzzzxxxzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
