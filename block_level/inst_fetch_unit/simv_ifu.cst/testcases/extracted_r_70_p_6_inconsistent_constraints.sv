class c_70_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_70_6;
    c_70_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz10x1110000xx0xz1x1z11z00001zzzxxxxzzzzxxzzxzxzxxzxzzxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
