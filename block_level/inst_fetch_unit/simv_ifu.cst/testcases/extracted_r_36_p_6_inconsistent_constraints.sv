class c_36_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_36_6;
    c_36_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110111011x1xzzx1z100xzzxx100z1z1xxzzzxxxzzzxxzzxxxzxxxxzzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
