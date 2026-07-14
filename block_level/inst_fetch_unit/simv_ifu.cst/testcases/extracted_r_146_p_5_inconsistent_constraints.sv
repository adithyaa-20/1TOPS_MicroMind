class c_146_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_146_5;
    c_146_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxxx1x1xxx1z0z0zz00z1xzz1xxx00zzxxzxxzzzxxxxzzzzxxzxxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
