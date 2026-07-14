class c_192_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_192_6;
    c_192_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10zz1x0111zz11xzx1z00xzz100xxzzxxzxxxxxxzzxzzxzxzxxzzxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
