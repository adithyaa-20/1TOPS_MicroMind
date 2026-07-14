class c_184_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_184_6;
    c_184_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x111100010z00xz1zxxzxx100z1z10xzxxzxzxxxzxxzxzzzzzzzxxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
