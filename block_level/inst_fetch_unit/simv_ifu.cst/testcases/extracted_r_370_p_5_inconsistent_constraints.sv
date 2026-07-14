class c_370_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_370_5;
    c_370_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx101z1zxx00xzzzx010z1zxzz1x00z0xzxxzzxzxxzzzzxxxzxzxzzxzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
